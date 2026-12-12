// World coordinates in metres. The same deformation is used in the shadow pass.
export const vertex = `
attribute vec3 tint;
attribute float occlusion, wind, joint;
uniform float seconds, stride, pace, sprint, role;
varying vec3 P,N,C;
varying vec2 st;
varying float ao;
const float tau=6.2831853;
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
float ramp(float x){return smoothstep(0.,1.,x);}
vec3 foot(float side){
    float t=fract(stride+(side>0.?0.5:0.));
    float k=mix(.5,.33,sprint),f=ramp((t-k)/(1.-k));
    float dx=mix(.65,1.24,sprint)*(k-2.*t+2.*f);
    float lift=sin(3.14159*clamp((t-k)/(1.-k),0.,1.));
    return mix(vec3(-.069*side,0.,0.),vec3(dx,0.,mix(.11,.18,sprint)*lift*lift),pace);
}
void animate(inout vec3 p,inout vec3 n){
    float a=tau*stride,h=p.z,b=joint, wave=sin(a);
    vec3 shift=mix(vec3(.005*sin(seconds),.006*cos(seconds),.006*sin(2.*seconds)),
        vec3(.071*sprint,-.031*wave,(.033+.019*sprint)*wave*wave-.018),pace);
    float turn=-mix(.019*sin(seconds),.106*cos(a),pace);
    if(b==5.||b==13.||b==11.){
        float k=.53-.22*sprint,t=fract(stride),f=clamp((t-k)/(1.-k),0.,1.);
        float dx=mix(.65,1.24,sprint)*pace*(k-2.*t+2.*ramp(f));
        mat2 lean=rot(dx/1.39);
        vec3 q=p;q.x-=.387;q.xz=lean*q.xz;
        q+=vec3(.387+dx,shift.y*.36,.109*pace*pow(max(sin(3.14159*f),0.),2.));
        p=mix(p+shift,q,b==11.?ramp((p.x-.068)/.26):1.);
        n.xz=lean*n.xz;
    }else if(b>=6.&&b<=9.){
        float k=b>=8.?0.:ramp((h-.07)/.31);
        vec3 step=foot(mod(b,2.)==0.?1.:-1.);
        p+=step*(1.-.88*k)+vec3(.012+step.z*.21,shift.y,shift.z)*k;
    }else if(b==10.||b==12.){
        mat2 swing=rot(mix(.026*sin(seconds),.36*cos(a),pace)*ramp((1.49-h)/.45));
        p.z-=1.43;p.xz=swing*p.xz;p.z+=1.43;p+=shift;n.xz=swing*n.xz;
    }else{
        if(b==2.)turn=.48*turn-.026*sin(seconds*1.4);
        if(b==3.||b==4.){
            float k=ramp((1.19-h)/.93),front=ramp(p.x*5.+.28);
            vec3 step=mix(foot(1.),foot(-1.),ramp(.5-p.y*4.));
            shift+=k*vec3(step.x*(step.x>0.?.23+.72*front:.74-.68*front),0.,step.z*.53-shift.z*.65);
            turn*=1.-k;
        }
        p.xy=rot(turn)*p.xy;n.xy=rot(turn)*n.xy;p+=shift;
    }
    float w=sin(8.*h+4.*p.y-3.6*seconds)+.41*sin(18.*h+7.*p.x-5.61*seconds);
    p+=wind*vec3(.059*w-.056*pace,.075*w,.031*w);
}
void main(){
    vec3 p=position,n=normal;
    if(role==1.)animate(p,n);
    else p+=wind*vec3(.027,.04,.055)*(sin(p.x*1.71+p.y*3.-seconds*2.)+.28*cos(p.x*4.+seconds*3.5));
    P=(modelMatrix*vec4(p,1.)).xyz;N=mat3(modelMatrix)*n;
    st=uv;C=tint*tint;ao=occlusion;
    gl_Position=projectionMatrix*viewMatrix*vec4(P,1.);
}`;

const common=`
uniform vec3 sun;
uniform sampler2D shadows;
uniform mat4 lightSpace;
uniform float seconds;
float saturate(float x){return clamp(x,0.,1.);}
float hash(vec2 p){
    vec3 p3=fract(p.xyx*.1031);p3+=dot(p3,p3.yzx+33.33);
    return fract((p3.x+p3.y)*p3.z);
}
float noise(vec2 p){
    vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
    return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
vec3 projectSun(vec3 p){return (lightSpace*vec4(p,1.)).xyz*.5+.5;}
float inLight(vec3 q){return step(q.z,texture2D(shadows,q.xy).r);}
vec3 fogLight(vec3 d){
    float x=max(0.,dot(sun,d));
    return vec3(.39,.348,.36)+vec3(1.,.51,.23)*(.28*pow(x,8.)+.31*pow(x,51.));
}
`;

export const surface=common+`
uniform highp sampler3D field;
uniform sampler2D pattern,rough,trail,dust,reflected,art;
uniform mat4 reflectionSpace;
uniform vec3 walker;
uniform float role,kind,bounce,mirroring,mirrors,texel;
uniform vec3 lamps[6];
varying vec3 P,N,C;
varying vec2 st;
varying float ao;
vec3 lobe(vec3 q,float axis,float cosine){
    q.x=(q.x+axis+(cosine<0.?3.:0.))/6.;
    vec3 energy=texture(field,q).rgb;
    return 1.5*energy*energy;
}
vec3 indirect(vec3 p,vec3 n){
    vec3 h=vec3(109,37,19);
    vec3 q=clamp((p-vec3(-7,-5.76,.08))/.32+.5,vec3(.5),h-.5)/h;
    vec3 w=n*n;
    return lobe(q,0.,n.x)*w.x+lobe(q,1.,n.y)*w.y+lobe(q,2.,n.z)*w.z;
}
float visibility(vec3 p,vec3 n){
    float tilt=abs(dot(n,sun));
    vec3 q=projectSun(p+n*(.018-.012*tilt)+sun*.012);
    if(any(greaterThan(abs(q-.5),vec3(.498))))return 1.;
    vec2 tap=vec2(.81,.29);
    float sum=0.;
    for(int j=0;j<10;j++){
        sum+=inLight(q+vec3(tap*sqrt(float(j)+.5)*texel*.71,0.));
        tap=mat2(-.7374,.6755,-.6755,-.7374)*tap;
    }
    return sum*.1;
}
vec3 perturb(vec3 n,vec2 uv,vec2 slope){
    vec3 dp1=dFdx(P),dp2=dFdy(P);
    vec2 st1=dFdx(uv),st2=dFdy(uv);
    vec3 a=cross(dp2,n),b=cross(n,dp1);
    vec3 t=a*st1.x+b*st2.x, v=a*st1.y+b*st2.y;
    return normalize(n+(t*slope.x-v*slope.y)*inversesqrt(max(1.e-16,max(dot(t,t),dot(v,v)))));
}
void main(){
    if(mirroring>.5&&P.z<.026)discard;
    vec3 eye=cameraPosition-P;
    float dist=length(eye);vec3 V=eye/dist;
    vec3 ng=normalize(N);if(dot(ng,V)<0.)ng=-ng;
    vec3 albedo=C;
    vec2 uv=st;
    bool metal=kind==14.||kind==15.;
    bool cloth=kind==3.||kind==7.;
    bool ground=kind==0.;
    bool leaf=kind==9.&&P.z>2.;
    float weather=noise(P.xy*.74+P.z*.64);vec3 scan=texture2D(pattern,uv).rgb;
    if(kind==16.){
        vec3 paint=texture2D(art,uv).rgb;
        float wear=smoothstep(.29,.72,scan.b+.27*(weather-.5)+.13*(noise(P.xy*17.+P.z*10.)-.5));
        albedo*=mix(vec3(1.),paint*paint,.34+.66*wear);
    }
    if((kind==3.||kind==7.)&&role==0.){
        float fade=smoothstep(.15,.61,weather+.33*(scan.b-.5));
        float border=abs(fract(uv.x*.5)-.5);
        float stitch=abs(fract(uv.y*8.)-.5);
        float trim=1.-smoothstep(.018,.026,abs(border-.39));
        albedo=mix(albedo,vec3(.41,.238,.081),trim*fade*(.26+.66*step(stitch,.29)));
        albedo*=.71+.48*noise(P.xy*5.+P.z*2.8);
    }
    if(role==1.&&cloth){
        vec3 thread=texture2D(pattern,uv*2.64).rgb;
        scan.b=clamp(.5+1.58*(scan.b-.5)+.74*(thread.b-.5),.24,.85);
    }
    float roughness=texture2D(rough,uv).r;
    float wet=0.;
    if(ground){
        vec2 q=P.xy;
        float track=abs(abs(q.y)-.88-.12*sin(.7*q.x)-.036*cos(1.73*q.x));
        float edge=smoothstep(.6,2.8,abs(q.y));
        vec3 hard=texture2D(trail,q*.22).rgb;
        vec3 fine=texture2D(dust,q*.56).rgb;
        float grit=saturate(.25+edge*.46+.45*noise(q*1.35)+.39*noise(q*4.5)-.45*exp(-track*9.));
        scan=mix(mix(fine,hard,smoothstep(.27,.78,weather)),scan,grit);
        albedo*=.65+.51*weather+.17*noise(q*6.);
        float water=length((q-vec2(4.7,-1.56))*vec2(.51,1.3));
        water=min(water,length((q-vec2(12.3,1.8))*vec2(.62,1.26)));
        float rim=water-.46*noise(3.*q)-.16*noise(11.*q);
        wet=1.-smoothstep(.43,.55,rim);
        albedo*=.44+.56*smoothstep(.42,1.03,rim);
        roughness=mix(.76,.13,wet);
    }
    vec2 slope=scan.rg*2.-1.;
    float strength=ground?1.28:cloth?.63:1.02;
    vec3 n=perturb(ng,uv,slope*strength);
    n=normalize(mix(n,vec3(.0,.0,1.)+vec3(slope*.034,0.),wet));
    float detail=clamp(scan.b*2.,.28,1.68);
    albedo*=mix(1.,detail*detail,metal?.44:cloth?.96:1.);
    if(kind==13.){albedo=scan*scan*.64;n=ng;roughness=.62;}
    if(role==0.&&!ground&&!cloth){
        float stains=noise(P.xy*3.4+P.z*vec2(.52,2.5));
        albedo*=.69+.37*weather+.25*stains;
        albedo*=mix(vec3(.45,.325,.26),vec3(1.),smoothstep(-.16,.47,P.z+.14*stains));
    }
    if(metal)roughness=.24+.19*weather;
    if(role==2.&&kind==10.){
        vec2 joint=abs(fract(st*vec2(4.,9.))-.5);
        float edge=max(joint.x,joint.y);
        albedo*=1.-.16*smoothstep(.43,.5,edge);
    }
    float aoLocal=ao;
    if(ground){
        vec2 f=P.xy-walker.xy;
        aoLocal*=1.-.68*exp(-dot(f,f)*6.3);
        aoLocal*=1.-.24*exp(-dot(f,f)*1.22);
    }
    float vis=role==2.?1.:visibility(P,ng);
    float diffuse=max(0.,dot(n,sun))*smoothstep(-.095,.08,dot(ng,sun));
    float wrap=cloth?.15:leaf?.29:0.;
    diffuse+=wrap*max(0.,-dot(ng,sun));
    vec3 ambient=vec3(.079,.139,.226)*(.69+.48*n.z);
    vec3 gi=role==2.?vec3(.113,.075,.049):indirect(P+ng*.18,n);
    ambient+=gi*bounce*vec3(.93,1.05,1.23);
    if(role==1.)ambient+=vec3(.136,.109,.098)*bounce;
    vec3 direct=vec3(5.13,3.27,1.76)*vis*(role==1.?.66:1.);
    vec3 light=albedo*(ambient*aoLocal+direct*diffuse);
    vec3 H=normalize(sun+V);
    float nv=saturate(dot(n,V)),nh=saturate(dot(n,H)),lh=saturate(dot(H,V));
    float a2=pow(clamp(roughness,.17,.97),4.);
    float denom=nh*nh*(a2-1.)+1.;
    float D=a2/(3.14159*denom*denom+.00001);
    float k=roughness*roughness*.5;
    vec3 F0=metal?albedo:vec3(.028);
    vec3 F=mix(F0,vec3(1.),pow(1.-lh,5.));
    light+=direct*F*D*diffuse/(4.*mix(diffuse,1.,k)*mix(nv,1.,k)+.001);
    if(metal){
        vec3 r=reflect(-V,n);
        light+=albedo*(vec3(.22,.17,.13)+vec3(.8,.65,.46)*smoothstep(.11,.38,r.z)+vec3(2.,1.2,.53)*pow(max(0.,dot(r,sun)),8.));
    }
    if(kind==10.||(kind==14.&&role==2.)){
        float sunlit=smoothstep(-.53,.15,dot(ng,sun));
        light+=albedo*(kind==14.?vec3(3.4,1.85,.42):vec3(.68,.53,.35))*sunlit;
    }
    if(role==1.||cloth){
        float rim=pow(1.-nv,3.2)*pow(max(0.,dot(-V,sun)),3.);
        light+=vec3(1.,.70,.43)*rim*(.186+vis*.87)*aoLocal;
    }
    if(role!=2.){
        for(int i=0;i<6;i++){
            vec3 to=lamps[i]-P;
            float d2=dot(to,to);
            float flicker=.89+.09*sin(seconds*14.+float(i)*7.)+.05*sin(seconds*22.);
            light+=vec3(1.,.33,.056)*flicker*(.13*albedo*max(0.,dot(normalize(to),n))/(.064+d2*d2)+.006/(.011+d2*13.));
        }
    }
    if(kind==17.)light=vec3(13.,4.,.47)*(.89+.1*sin(seconds*14.));
    if(ground&&mirrors>.5&&wet>.01){
        vec4 q=reflectionSpace*vec4(P,1.);
        vec2 projected=.5+.5*q.xy/q.w+n.xy*.22;
        vec3 mirror=texture2D(reflected,projected).rgb;
        light=mix(light,mirror,(.22+.73*pow(1.-nv,4.))*wet);
    }
    float air=dist<34.?dist*.0032:.1088+.445*(1.-exp(-(dist-34.)*.012));
    float altitude=smoothstep(12.,164.,P.z);
    float fog=(1.-exp(-air))*(1.-.53*altitude);
    light=mix(light,fogLight(-V),fog);
    gl_FragColor=vec4(light,1.);
}`;

export const quad=`
varying vec2 coord;
void main(){coord=uv;gl_Position=vec4(position.xy,0.,1.);}
`;
const ray=`
varying vec2 coord;
uniform mat4 rays;
vec3 direction(){return (rays*vec4(coord*2.-1.,1.,1.)).xyz;}
`;
export const sky=common+ray+`
uniform sampler2D clouds;
void main(){
    vec3 d=normalize(direction());
    float h=max(0.,d.z),a=atan(d.y,d.x);
    vec2 uv=vec2(.6-(a+.345)/6.2831853,.5-asin(d.z)/3.14159);
    vec3 value=texture2D(clouds,uv+vec2(seconds*.00014,0.)).rgb;
    float cl=smoothstep(.25,.94,value.r);
    float r=length(d-sun);
    float fade=exp(-h*9.3);
    vec3 col=mix(vec3(.021,.080,.147),vec3(1.54,.75,.34),fade);
    col*=.66+.45*value.b;
    col+=mix(vec3(.139,.133,.151),vec3(1.54,.81,.37),fade)*cl*cl*cl*cl;
    col+=vec3(1.,.53,.18)*(exp(-r*8.5)*(.48+1.02*cl)+2.1*exp(-r*28.));
    col+=vec3(1.,.717,.347)*(14.*exp(-r*69.)+28.*(1.-smoothstep(.013,.0146,r)));
    gl_FragColor=vec4(col,1.);
}`;
export const mist=common+ray+`
uniform sampler2D depthMap,frame;
uniform float nearClip,farClip,volume;
uniform vec3 origin;
void main(){
    float z=texture2D(depthMap,coord).r;
    float eye=nearClip*farClip/(farClip-z*(farClip-nearClip));
    vec3 d=direction();
    float end=min(27.,eye*length(d));
    d=normalize(d);
    float start=hash(gl_FragCoord.xy);
    vec3 q=projectSun(origin);
    vec3 stepRay=(projectSun(origin+end*d)-q)/28.;
    q+=stepRay*start;
    float lit=0.;
    for(int i=0;i<28;i++){
        if(max(abs(q.x-.5),abs(q.y-.5))<.499)lit+=inLight(q);
        q+=stepRay;
    }
    float alignment=max(dot(d,sun),0.);
    float energy=(.077+.19*pow(alignment,9.)+.364*pow(alignment,67.))*min(15.,end)*lit/28.*.037;
    vec3 shine=texture2D(frame,coord).rgb;
    vec3 glare=max(vec3(0.),shine-.88)*.104;
    gl_FragColor=vec4(glare+volume*vec3(1.,.583,.255)*energy,1.);
}`;
export const blur=`
varying vec2 coord;
uniform sampler2D veil;
uniform vec2 offset;
void main(){
    vec3 sum=.227027*texture2D(veil,coord).rgb;
    for(int j=-1;j<=1;j+=2){
        sum+=.316216*texture2D(veil,coord+float(j)*offset*1.384615).rgb;
        sum+=.07027*texture2D(veil,coord+float(j)*offset*3.230769).rgb;
    }
    gl_FragColor=vec4(sum,1.);
}`;
export const finish=common+`
varying vec2 coord;
uniform sampler2D frame,haze,depthMap;
uniform float nearClip,farClip,portrait;
float cameraZ(vec2 uv){
    return nearClip*farClip/(farClip-texture2D(depthMap,uv).r*(farClip-nearClip));
}
uniform float exposure;
uniform vec2 pixel;
vec3 film(vec3 c){
    vec3 v=max(c,vec3(.0));
    return clamp((v*(2.51*v+.03))/(v*(2.43*v+.59)+.14),0.,1.);
}
void main(){
    vec2 p=coord-.5;
    vec3 c=texture2D(frame,coord).rgb;
    vec3 around=texture2D(frame,coord+pixel).rgb+texture2D(frame,coord-pixel).rgb+
        texture2D(frame,coord+pixel*vec2(1,-1)).rgb+texture2D(frame,coord+pixel*vec2(-1,1)).rgb;
    c+=clamp(c-.25*around,-.32*c,.32*c)*.36;
    float z=cameraZ(coord);
    if(z<23.){
        // Neighbouring depth differences darken small crevices and contacts.
        float occ=0.;
        float r=clamp(.11/z,.003,.041);
        vec2 dir=vec2(r*pixel.x/pixel.y,0.);
        for(int i=0;i<6;i++){
            vec2 v=mix(.24,1.,float(i)/5.)*dir;
            float a=clamp(z-cameraZ(coord+v),-.25,.25);
            float b=clamp(z-cameraZ(coord-v),-.25,.25);
            float close=1.-smoothstep(.16,.25,max(abs(a),abs(b)));
            occ+=close*smoothstep(.004,.062,a+b);
            dir=mat2(-.7374,.6755,-.6755,-.7374)*dir;
        }
        c*=1.-.105*occ;
    }
    float focus=portrait>.5?smoothstep(1.12,2.86,z):.0;
    if(focus>.01){
        vec3 disk=vec3(0.);float weight=.01;
        vec2 dir=vec2(1.,0.);
        for(int i=0;i<28;i++){
            vec2 q=coord+dir*(.0022*focus/pixel.y)*pixel*sqrt(float(i)+.5);
            float w=smoothstep(1.18,1.76,cameraZ(q));
            disk+=texture2D(frame,q).rgb*w;weight+=w;
            dir=mat2(-.7374,.6755,-.6755,-.7374)*dir;
        }
        c=mix(c,disk/weight,min(weight,1.)*focus);
    }
    c+=texture2D(haze,coord).rgb;
    c=film(max(c-.008,vec3(.0))*exposure*(1.02-1.14*dot(p,p)));
    c=pow(c,vec3(.474,.47,.46));
    float luma=dot(c,vec3(.21,.72,.07));
    c=mix(vec3(luma),c,.948);
    c+=vec3(.008,.018,.027)*(1.-smoothstep(.03,.54,luma));
    c+=(hash(gl_FragCoord.xy+fract(seconds)*250.)-.5)*.019;
    gl_FragColor=vec4(c,1.);
}`;
