import * as T from './vendor/three.module.min.js';
import * as L from './light.js';

const V=T.Vector3, U=value=>({value});
const materials='Earth Clay Stone Flax Palm Timber Brick Robe Hide Reeds Casing Trail Dust Face Gold Copper Paint Wick'.split(' ');
const path='./assets/';
async function unpack(file){
  const res=await fetch(path+file);
  if(!res.ok)throw Error(file+' failed to load');
  const bytes=new Uint8Array(await res.arrayBuffer());
  if(bytes[0]!==31||bytes[1]!==139)return bytes.buffer;
  return new Response(new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'))).arrayBuffer();
}
function decode(data,make){
  const root=new T.Group();let cursor=0;
  function read(type,n){
    const start=cursor;cursor+=n*type.BYTES_PER_ELEMENT;
    return start%type.BYTES_PER_ELEMENT?new type(data.slice(start,cursor)):new type(data,start,n);
  }
  while(cursor<data.byteLength){
    const [id,count,size]=read(Uint32Array,3),bounds=read(Float32Array,6);
    const pos=read(Uint16Array,3*count),xyz=new Float32Array(pos.length);
    for(let i=0;i<pos.length;i++)xyz[i]=bounds[i%3]+bounds[i%3+3]*pos[i]/65535;
    const geometry=new T.BufferGeometry();
    const add=(name,array,n,normalized=true)=>geometry.setAttribute(name,new T.BufferAttribute(array,n,normalized));
    add('position',xyz,3,false);
    add('normal',read(Int8Array,3*count),3);
    add('tint',read(Uint8Array,3*count),3);
    geometry.setAttribute('uv',new T.Float16BufferAttribute(read(Uint16Array,2*count),2));
    add('occlusion',read(Uint8Array,count),1);
    add('wind',read(Uint8Array,count),1);
    add('joint',read(Uint8Array,count),1,false);
    const indices=read(Uint32Array,size);
    for(let i=1;i<size;i++)indices[i]+=indices[i-1];
    geometry.setIndex(new T.BufferAttribute(indices,1));
    geometry.computeBoundingSphere();
    const mesh=make(geometry,id);
    mesh.name=materials[id];
    root.add(mesh);
  }
  return root;
}
function target(w,h,depth=false){
  return new T.WebGLRenderTarget(w,h,{type:T.HalfFloatType,depthBuffer:depth,
    depthTexture:depth?new T.DepthTexture(w,h,T.UnsignedIntType):null});
}
function shader(vertexShader,fragmentShader,uniforms){
  return new T.ShaderMaterial({vertexShader,fragmentShader,uniforms,side:T.DoubleSide});
}
function motes(uniforms){
  const g=new T.BufferGeometry(),points=[];
  for(let i=0;i<2900;i++)points.push(Math.random()*36-7,Math.random()*9-4.5,Math.random()*5);
  g.setAttribute('position',new T.Float32BufferAttribute(points,3));
  const m=shader(`
    uniform float seconds;
    uniform mat4 lightSpace;
    uniform sampler2D shadows;
    varying float gain;
    void main(){
      vec3 p=position;
      p.y+=sin(seconds*.45+p.x*1.4)*.42;
      p.x+=.42*sin(seconds*.72+p.z)+.56*cos(.51*seconds+p.y);
      p.z+=.21*cos(seconds*.67+p.y*3.);
      vec3 q=(lightSpace*vec4(p,1.)).xyz*.5+.5;
      vec4 eye=modelViewMatrix*vec4(p,1.);
      gain=step(q.z,texture2D(shadows,q.xy).r)*smoothstep(.28,1.4,-eye.z)*(.41+.33*sin(p.x*72.));
      gl_Position=projectionMatrix*eye;
      gl_PointSize=clamp(10./max(.2,-eye.z),1.4,6.);
    }`,`varying float gain;
    void main(){float r=length(gl_PointCoord-.5)*2.;
      gl_FragColor=vec4(vec3(1.,.71,.34)*gain*(1.-smoothstep(.0,1.,r)),1.);}`,uniforms);
  m.transparent=true;m.depthWrite=false;m.blending=T.AdditiveBlending;
  return new T.Points(g,m);
}
// Small silhouettes above the plateau. Each pair of wings flexes about the body.
function flock(uniforms){
  const vertices=[],ids=[];
  for(let i=0;i<11;i++){
    function triangle(a,b,c){vertices.push(...a,...b,...c);ids.push(i,i,i)}
    triangle([0,.31,.02],[.078,-.29,0],[-.078,-.29,0]);
    for(const side of [-1,1]){
      const root=[0,.09,0],tail=[0,-.14,0],elbow=[side*.41,.152,.087];
      const inner=[side*.35,-.069,.07],tip=[side*.786,-.1,.036];
      triangle(root,elbow,inner);triangle(root,inner,tail);triangle(elbow,tip,inner);
    }
  }
  const g=new T.BufferGeometry();
  g.setAttribute('position',new T.Float32BufferAttribute(vertices,3));
  g.setAttribute('bird',new T.Float32BufferAttribute(ids,1));
  const m=shader(`
    attribute float bird;
    uniform float seconds;
    void main(){
      float t=seconds+bird*1.97;
      float side=mod(bird,2.)*2.-1.;
      vec3 p=position;
      p.z+=abs(p.x)*(.14+.61*sin(t*6.3)*smoothstep(-.6,.65,cos(t*.86)));
      p.xy=mat2(.77,-.638,.638,.77)*p.xy;
      p+=vec3(87.+sin(bird*1.72)*7.+sin(t*.7)*1.7,
        mod(2.92*seconds+64.-bird*1.82,142.)-71.,
        26.3+.91*cos(bird*6.81)+side*bird*.49+sin(t*.7)*.52);
      gl_Position=projectionMatrix*viewMatrix*vec4(p,1.);
    }`,`void main(){gl_FragColor=vec4(.178,.115,.079,1.);}`,uniforms);
  const mesh=new T.Mesh(g,m);mesh.frustumCulled=false;return mesh;
}
export async function createWorld(canvas,progress){
  const renderer=new T.WebGLRenderer({canvas,antialias:false,powerPreference:'high-performance',alpha:false});
  if(!renderer.extensions.has('EXT_color_buffer_float'))throw Error('This display needs WebGL 2 with floating-point color.');
  renderer.autoClear=false;
  renderer.debug.onShaderError=(gl,program,v,f)=>{
    const report=[gl.getProgramInfoLog(program),gl.getShaderInfoLog(v),gl.getShaderInfoLog(f)].join(' ');
    throw Error(report);
  };
  const mobile=matchMedia('(pointer:coarse)').matches;
  const camera=new T.PerspectiveCamera(45,1,.065,1800);
  camera.up.set(0,0,1);
  const scene=new T.Scene(),quadCam=new T.Camera(),square=new T.PlaneGeometry(2,2);
  const frame=target(1,1,true),water=target(1,1,true),mist=target(1,1),temp=target(1,1);
  const size=mobile?1536:3072;
  const shadow=new T.WebGLRenderTarget(size,size,{depthTexture:new T.DepthTexture(size,size)});
  const light=new T.OrthographicCamera(-14,14,9,-9,1,81);
  const sun=new V(1,-.252,.214).normalize(),center=new V(10,0,1.65);
  light.up.set(0,0,1);light.position.copy(center).addScaledVector(sun,44);
  light.lookAt(center);light.updateMatrixWorld();
  const matrix=c=>new T.Matrix4().multiplyMatrices(c.projectionMatrix,c.matrixWorldInverse);
  const lamps=[[1,-5],[1,.27],[1,5.54],[-1,-5],[-1,.27],[-1,23.95]].map(([d,x])=>new V(x+1.81,2.32*d,1.825));
  const common={
    seconds:U(0),sun:U(sun),stride:U(0),pace:U(0),sprint:U(0),lamps:U(lamps),
    shadows:U(shadow.depthTexture),lightSpace:U(matrix(light)),texel:U(1/size),
    walker:U(new V()),rays:U(new T.Matrix4()),nearClip:U(camera.near),farClip:U(camera.far),
    reflected:U(null),reflectionSpace:U(new T.Matrix4()),mirroring:U(0),mirrors:U(mobile?0:1),
    bounce:U(1),volume:U(1),exposure:U(.845),pixel:U(new T.Vector2()),offset:U(new T.Vector2())
  };
  const load=new T.TextureLoader(),maps={};
  let loaded=0;
  const done=()=>progress(++loaded/34);
  async function map(file,tag){
    const tex=await load.loadAsync(path+file);
    tex.flipY=false;tex.wrapS=tex.wrapT=T.RepeatWrapping;tex.anisotropy=mobile?2:4;
    maps[tag]=tex;done();
  }
  const binary=await Promise.all([
    ...['moses.mesh','market.mesh','city.mesh','bounce.rgb'].map(k=>unpack(k+'.gz').then(data=>{done();return data})),
    unpack('detail.mesh.gz').then(data=>{done();return data}),map('faience.svg','art'),map('sky.jpg','sky'),map('face.jpg','Face'),
    ...materials.slice(0,13).flatMap(key=>[map(key+'.jpg',key),map(key+'R.webp',key+'R')])
  ]);
  const rgb=new Uint8Array(binary[3]),rgba=new Uint8Array(109*6*37*19*4);
  if(rgb.length*4!==rgba.length*3)throw Error('Wrong light volume size');
  for(let i=0,j=0;i<rgb.length;i+=3,j+=4){
    rgba[j]=rgb[i];rgba[j+1]=rgb[i+1];rgba[j+2]=rgb[i+2];rgba[j+3]=255;
  }
  const grid=new T.Data3DTexture(rgba,109*6,37,19);
  grid.format=T.RGBAFormat;grid.minFilter=grid.magFilter=T.LinearFilter;grid.unpackAlignment=1;grid.needsUpdate=true;
  Object.assign(common,{art:U(maps.art),portrait:U(0),field:U(grid),clouds:U(maps.sky),trail:U(maps.Trail),dust:U(maps.Dust)});
  const cast=shader(L.vertex,'void main(){gl_FragColor=vec4(1.);}',{...common,role:U(0)});
  const castHero=shader(L.vertex,cast.fragmentShader,{...common,role:U(1)});
  const groups=[1,0,2,0].map((role,i)=>decode(binary[i===3?4:i],(geometry,id)=>{
    const key=id===16?"Stone":materials[id], uniforms={...common,role:U(role),kind:U(id),pattern:U(maps[key]||maps.Clay),rough:U(maps[key+'R']||maps.ClayR)};
    const mesh=new T.Mesh(geometry,shader(L.vertex,L.surface,uniforms));
    mesh.userData.shadow=role===1?castHero:cast;mesh.userData.surface=mesh.material;
    return mesh;
  }));
  const [hero,market,city,detail]=groups;
  scene.add(...groups);
  const dust=motes(common),birds=flock(common);scene.add(dust,birds);
  function plane(fragment,uniforms={}){
    const m=shader(L.quad,fragment,{...common,...uniforms});
    m.depthWrite=m.depthTest=false;
    const q=new T.Mesh(square,m);q.frustumCulled=false;return q;
  }
  const sky=plane(L.sky), scatter=plane(L.mist,{depthMap:U(frame.depthTexture),frame:U(frame.texture),origin:U(camera.position)});
  const blurX=plane(L.blur,{veil:U(mist.texture)}),blurY=plane(L.blur,{veil:U(temp.texture)});
  const output=plane(L.finish,{depthMap:U(frame.depthTexture),frame:U(frame.texture),haze:U(mist.texture)});
  let frames=0;
  function resize(limit=mobile?850000:1920*1080){
    const w=innerWidth,h=innerHeight;
    const scale=Math.min(devicePixelRatio,Math.sqrt(limit/(w*h)));
    const W=Math.floor(w*scale),H=Math.floor(h*scale);
    renderer.setSize(W,H,false);
    camera.aspect=w/h;camera.updateProjectionMatrix();
    frame.setSize(W,H);water.setSize(Math.ceil(W/3),Math.ceil(H/3));
    for(const t of [mist,temp])t.setSize(Math.ceil(W/3),Math.ceil(H/3));
    common.pixel.value.set(1/W,1/H);frames=0;
  }
  resize();
  const reflection=camera.clone();
  function renderView(cam,target){
    renderer.setRenderTarget(target);renderer.clear();
    cam.updateMatrixWorld();
    common.rays.value.extractRotation(cam.matrixWorld).multiply(cam.projectionMatrixInverse);
    renderer.render(sky,quadCam);renderer.render(scene,cam);
  }
  function draw(time,player){
    common.seconds.value=time;common.stride.value=player.stride;common.pace.value=player.pace;
    common.sprint.value=player.sprint;
    hero.position.set(player.x,player.y,-.014);hero.rotation.z=player.heading;
    common.walker.value.copy(hero.position);
    city.visible=dust.visible=birds.visible=false;
    for(const g of [hero,market,detail])for(const m of g.children)m.material=m.userData.shadow;
    renderer.setRenderTarget(shadow);renderer.clear();renderer.render(scene,light);
    for(const g of [hero,market,detail])for(const m of g.children)m.material=m.userData.surface;
    city.visible=birds.visible=true;
    if(common.mirrors.value&&frames%2===0){
      reflection.copy(camera);
      const dir=camera.getWorldDirection(new V());dir.z*=-1;
      reflection.position.z*=-1;reflection.up.set(0,0,-1);
      reflection.lookAt(dir.add(reflection.position));
      common.reflected.value=null;common.mirroring.value=1;
      renderView(reflection,water);
      common.reflectionSpace.value.copy(matrix(reflection));common.reflected.value=water.texture;
      common.mirroring.value=0;
    }
    dust.visible=true;renderView(camera,frame);
    renderer.setRenderTarget(mist);renderer.render(scatter,quadCam);
    common.offset.value.set(1.24/mist.width,0);
    renderer.setRenderTarget(temp);renderer.render(blurX,quadCam);
    common.offset.value.set(0,1.24/mist.height);
    renderer.setRenderTarget(mist);renderer.render(blurY,quadCam);
    renderer.setRenderTarget(null);renderer.render(output,quadCam);frames++;
  }
  return {draw,resize,camera,common};
}
