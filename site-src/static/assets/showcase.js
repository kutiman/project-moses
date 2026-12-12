// Keep the 3D runtime off the network until a visitor chooses to play.
const link = document.querySelector('#launch-walk');
const stage = document.querySelector('#giza');
if (stage.showModal) {
  link.setAttribute('aria-haspopup', 'dialog');
  link.addEventListener('click', event => {
    if (event.button || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    const frame = document.createElement('iframe');
    frame.title = 'First Light · Walk through Giza';
    frame.allowFullscreen = true;
    frame.src = link.href + '?walk';
    frame.addEventListener('load', () => frame.focus(), { once: true });
    stage.append(frame);
    stage.showModal();
  });
  stage.addEventListener('close', () => {
    stage.querySelector('iframe')?.remove();
    link.focus({ preventScroll: true });
  });
}
