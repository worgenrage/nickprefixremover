# Nick Prefix Remover

Keep chat tidy by hiding recognised nickname labels added at the start of messages by other addons. Works with **WoW Classic Era**, **The Burning Crusade Classic Anniversary**, and **WoW Forever**.

```text
(Krix): Hello guild!  →  Hello guild!
```

## What it does

When enabled for a chat channel, Nick Prefix Remover checks incoming messages for a nickname-shaped label at the very beginning. If the label matches a supported format, it hides just that label and leaves the message itself and the rest of the chat information intact.

The formats are commonly used by addons such as **Name2Chat** and **Incognito**. This addon does not identify which addon sent a message; it recognises text patterns. It is a chat-prefix filter, not a general-purpose message or spam filter.

## Get started

1. Install the `NickPrefixRemover` folder in your WoW `Interface/AddOns` folder.
2. Restart the game or type `/reload`.
3. Open the addon with `/npr config` and choose the chat channels you want it to check.
4. On first launch, read the notice. Filtering works according to your selected settings whether or not you accept it.

Choose **Continue** after ticking **I understand and accept this limitation** to save your acknowledgement account-wide and stop seeing the notice. **Not now** closes the notice for the current session; it does not disable filtering, and the notice appears again each time you launch the game until you accept.

## Recognised formats

Names can be wrapped in parentheses, square brackets, braces, or angle brackets. The nickname may contain spaces, and extra spaces around it are allowed.

```text
(Krix): Hello!
( Krix Valami ) : Hello!
[Krix]: Hello!
{Krix}: Hello!
<Krix>: Hello!
[Krix] Hello!
(Krix) Hello!
```

Colon-separated formats are always checked. **Recognise prefixes without a colon** is on by default and enables examples like `[Krix] Hello!`; turn it off if you only want colon-separated matches. The message must contain actual text after the label.

## What stays untouched

The addon avoids several common lookalikes, including raid markers, numbered labels, common trade tags (`WTS`, `WTB`, `WTT`, `LFM`, `LFG`, `LF`, `LFW`), links, and unusually long labels. A label with no message after it—such as `(sorry was afk)`—is not removed.

Matching is based on appearance, so it can still mistake ordinary text for a nickname. For example, with colonless matching enabled, `(something) I agree` looks like a prefix followed by a message. If a real message is changed, turn off **Recognise prefixes without a colon** or disable filtering for that channel.

WoW Forever may mark some chat text as secret in restricted situations. The addon cannot read or change those messages, so they remain untouched.

## Choose where it works

Filtering can be enabled or disabled separately for Guild, Officer, Party, Raid, Instance / Battleground, custom channels, Say, Yell, Whisper, Battle.net Whisper, and Community chat. Party, Raid, and Instance settings also cover messages from their leaders. Only selected channels are checked; Guild chat is enabled by default and the other channel filters are off by default.

## Settings and commands

Open the standalone window with `/npr config`, or open the Blizzard settings page with `/npr options` (also `/npr settings`). The standalone configuration and first-launch notice windows can be moved by dragging their title area. In WoW Forever, the addon is also available from the minimap addon menu. Settings apply immediately, and each checkbox has a tooltip explaining what it controls.

| Command | What it does |
| --- | --- |
| `/npr` or `/npr config` | Open the configuration window. |
| `/npr options` or `/npr settings` | Open the Blizzard settings page. |
| `/npr on` / `/npr off` | Turn prefix filtering on or off. |
| `/npr status` | Show which channel filters are active. |
| `/npr guild`, `/npr officer` | Toggle Guild or Officer chat filtering. |
| `/npr party`, `/npr raid`, `/npr instance` | Toggle Party, Raid, or Instance / Battleground filtering. |
| `/npr channel`, `/npr communities` | Toggle custom-channel or Community filtering. |
| `/npr say`, `/npr yell` | Toggle Say or Yell filtering. |
| `/npr whisper`, `/npr bnwhisper` | Toggle character or Battle.net whisper filtering. |

`/nickprefix` is an alternative command prefix for `/npr`.

## Supported games

- World of Warcraft Classic Era
- The Burning Crusade Classic Anniversary
- WoW Forever

## Credits and support

Prefix formats are designed to work with messages produced by addons such as [Name2Chat](https://github.com/gOOv3R/Name2Chat) and Incognito. If you enjoy Nick Prefix Remover, you can support its development with a small [€2 PayPal donation](https://www.paypal.com/paypalme/worgenrage/2EUR). Thank you!

## License

This project is proprietary software. See [LICENSE.md](LICENSE.md) for permitted use and restrictions.
