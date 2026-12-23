// Hands the keyboard to the game (2026-12-23, the user: "the enter button to
// start the race does not work the first time the game loads").
//
// The engine hears keys only while its canvas has the focus, and asks for that
// once, as it boots. The game runs in a frame inside Reddit's page, which can
// hold the focus or take it back (its dialog, the post behind it); every key
// then went to Reddit until the player clicked the game. So the canvas asks
// again as the game appears, a little later (RETRY_MS), when the mouse moves
// over the game, and when the frame itself gets the focus. It never takes it
// from something else in this page (the COMMENT sheet).
//
// A browser may refuse a frame the focus before the player has clicked in it;
// then only a click helps, and nothing here can change that.

/** When to check again after the game has appeared, in ms. */
export const RETRY_MS = [300, 1000, 2500];

/** Watches from now on; call what it returns once the game is running. */
export function keepGameFocused(canvas: HTMLElement, page: Window = window): () => void {
  let running = false;
  const take = (): void => {
    const { activeElement, body } = page.document;
    if (!running) return;
    if (activeElement && activeElement !== body && activeElement !== canvas) return;
    if (activeElement === canvas && page.document.hasFocus()) return;
    canvas.focus({ preventScroll: true });
  };
  page.addEventListener('focus', take);
  page.addEventListener('pointermove', (event) => {
    if (event.pointerType === 'mouse') take();
  });
  return () => {
    running = true;
    take();
    for (const ms of RETRY_MS) page.setTimeout(take, ms);
  };
}
