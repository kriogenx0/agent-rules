# Screen and touch

Applies to every game. The browser rules apply to games that run in a web browser, including web views inside apps.

## Full screen and safe areas

- The game runs full screen, using the whole display or window, with no page scrolling, margins or browser chrome where the platform allows hiding it.
- Nothing the player needs sits under a device's notch, camera cutout, rounded corners, status bar or home indicator. Keep controls, text and HUD inside the safe area (in a browser, `env(safe-area-inset-*)` with `viewport-fit=cover`), while the game's world still fills the screen behind them.
- Expect the visible area to differ from the screen size: some devices and browsers leave space at the top or bottom, or change it as toolbars show and hide. Lay out from the size actually visible, and update on resize, rotation and toolbar changes.

## Controls

- On-screen controls never overlap each other, the HUD or the safe-area edges, at any screen size, aspect ratio or orientation the game supports.
- Each touch control is large enough to hit reliably (at least 44 by 44 points) with space between neighbors, so a thumb on one doesn't press another.

## No browser gestures

In a game, the browser's own gestures and selection only get in the way, so all of them are turned off:

- No text or image selection, and no selection highlight or callout on long press (`user-select: none`, `-webkit-touch-callout: none`, and no image dragging).
- No zooming: not by pinch, double tap, Ctrl or Cmd with + or −, or Ctrl or Cmd with the mouse wheel.
- No double-tap zoom or delay (`touch-action: none` on the game area).
- No scrolling, rubber-band bounce, pull to refresh or swipe navigation (`overscroll-behavior: none`, and no page that can scroll).
- No context menu on right click or long press in the game area, unless the game uses it.
- Keys the game uses (arrows, Space, Tab, Backspace) don't also scroll the page or move browser focus.
- Text the player types into, such as a name or chat field, still works normally.
