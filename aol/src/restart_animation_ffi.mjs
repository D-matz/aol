export function restart(elt_id) {
  document.getElementById(elt_id)?.getAnimations().forEach(a => {
    a.cancel();
    a.play();
  });
}
