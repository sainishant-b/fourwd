// Checks when the page hands the keyboard to the game (keep-focus.ts).

import assert from 'node:assert/strict';
import { test } from 'node:test';
import { RETRY_MS, keepGameFocused } from './keep-focus.ts';

function setup() {
  const listeners = new Map<string, (event: { pointerType?: string }) => void>();
  const timers: Array<{ run: () => void; ms: number }> = [];
  const body = { tagName: 'BODY' };
  const page = {
    document: { activeElement: body as unknown, body, focused: false, hasFocus: () => page.document.focused },
    addEventListener: (type: string, fn: (event: { pointerType?: string }) => void) => listeners.set(type, fn),
    setTimeout: (run: () => void, ms: number) => timers.push({ run, ms }),
  };
  const canvas = {
    calls: 0,
    focus() {
      this.calls += 1;
      page.document.activeElement = canvas;
      page.document.focused = true;
    },
  };
  const started = keepGameFocused(canvas as unknown as HTMLElement, page as unknown as Window);
  const fire = (type: string, event = {}) => listeners.get(type)?.(event);
  return { page, body, canvas, timers, started, fire };
}

test('once the game starts it takes the focus, and again if the host takes it back', () => {
  const { page, canvas, timers, started } = setup();
  assert.equal(canvas.calls, 0, 'not before the game runs');
  started();
  assert.equal(canvas.calls, 1);
  assert.deepEqual(timers.map((t) => t.ms), RETRY_MS);
  timers[0]!.run();
  assert.equal(canvas.calls, 1, 'nothing to do while the game has it');
  page.document.focused = false;   // Reddit's dialog took it
  timers[1]!.run();
  assert.equal(canvas.calls, 2);
});

test('the mouse coming over the game brings the focus back; a finger does not', () => {
  const { page, canvas, started, fire } = setup();
  fire('pointermove', { pointerType: 'mouse' });
  assert.equal(canvas.calls, 0, 'not while loading');
  started();
  page.document.focused = false;
  fire('pointermove', { pointerType: 'touch' });
  assert.equal(canvas.calls, 1);
  fire('pointermove', { pointerType: 'mouse' });
  assert.equal(canvas.calls, 2);
});

test('the frame getting the focus passes it on to the canvas', () => {
  const { page, body, canvas, started, fire } = setup();
  started();
  page.document.activeElement = body;
  fire('focus');
  assert.equal(canvas.calls, 2);
});

test("the player's own typing (the COMMENT sheet) keeps the focus", () => {
  const { page, canvas, timers, started, fire } = setup();
  started();
  page.document.activeElement = { tagName: 'TEXTAREA' };
  page.document.focused = false;
  fire('focus');
  fire('pointermove', { pointerType: 'mouse' });
  timers[0]!.run();
  assert.equal(canvas.calls, 1);
});
