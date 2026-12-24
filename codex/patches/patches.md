# YouTube Music 9.35.54 · 75 default patches

**Default** means Morphe selects the patch when building. **In build** means inferred inclusion in the reported 75-patch build. Many patches add a setting you can turn on later. A Yes in either column says nothing about the initial position of that setting.

The [audit](audit.md) explains how the selection was inferred and why the repository’s extra universal patch is outside this count.

## Playback & audio

| Patch | What it does | Default | In build | Behavior |
|---|---|:---:|:---:|---|
| Remove background playback restrictions | Keeps playback going when you leave the app, including for kids’ videos. | Yes | Yes | Background play |
| Enable exclusive audio playback | Lets you listen without playing the video. | Yes | Yes | Audio only |
| Enable audio/video switch | Lets you switch between song and video without Premium and shows the switch even when the app lists no alternative. | Yes | Yes | Song/video switch |
| Play album songs | Lets you play the song versions of album tracks in place of their music videos. | Yes | Yes | Album audio |
| Crossfade | Overlaps the end of one track with the beginning of the next for a smooth transition. | Yes | Yes | Crossfade |
| Disable audio ducking | Can keep notifications and other brief sounds from lowering the music volume. | Yes | Yes | Steady volume |
| Disable DRC audio | Lets you turn off dynamic range compression and loudness normalization to preserve volume differences. | Yes | Yes | Audio dynamics |
| Smart loudness control | Lets you set a target volume from the player menu and boost quiet tracks. | Yes | Yes | Volume adjustment |
| Force original audio | Can select the original soundtrack automatically. | Yes | Yes | Language choice |
| Skip silence | Can skip silent stretches during playback. | Yes | Yes | Silence skipping |
| Remember video quality | Lets you set default video quality and remember the last quality you chose. | Yes | Yes | Video quality |
| Playback speed | Lets you adjust how fast a track plays and how high or low it sounds. | Yes | Yes | Speed and pitch |
| A-B loop | Lets you long-press the seek bar to mark the beginning and end of a section to repeat. | Yes | Yes | Section repeat |
| Save start time | Can start a song at your chosen point each time it plays. | Yes | Yes | Custom start |
| Pause when muted | Can pause when you mute the phone and resume when you raise the volume. | Yes | Yes | Mute and resume |
| No automatic mix | Can keep a mix out of the queue so the autoplay setting decides whether more songs follow. | Yes | Yes | Single-song play |
| Disable dislike redirection | Lets you dislike a song without skipping it. | Yes | Yes | Dislike behavior |
| Queue likes filter | Can use Return YouTube Dislike counts to remove songs with few likes from mixes and radio while leaving playlists and albums alone. | Yes | Yes | Mix filtering |
| Playlist track tap action | Lets a tap on an album or playlist track play just that track or queue it without loading the entire collection. | Yes | Yes | Queue control |
| Remember repeat state | Can keep your repeat setting when you change tracks or playlists. | Yes | Yes | Repeat preference |
| Shuffle only unplayed album tracks | Can limit shuffle to the songs you have yet to hear on the current album. | Yes | Yes | Album shuffle |
| Remember shuffle state | Can keep shuffle set the way you left it when starting another track or playlist. | Yes | Yes | Shuffle preference |

## Ads & promos

| Patch | What it does | Default | In build | Behavior |
|---|---|:---:|:---:|---|
| Hide ads | Lets you hide video ads, full-screen ads and Premium promotions. | Yes | Yes | Ad-free playback |
| SponsorBlock | Lets you configure SponsorBlock to skip marked non-music sections within a track. | Yes | Yes | Sponsor skipping |

## Downloads & library

| Patch | What it does | Default | In build | Behavior |
|---|---|:---:|:---:|---|
| Downloads | Lets you download songs, albums and playlists in the app or through a separate downloader and export saved songs and videos to your device. | Yes | Yes | Offline copies |
| Smart downloads | Can save frequently played songs automatically and remove them when you stop listening to them. | Yes | Yes | Automatic downloads |
| Playlist tags | Lets you tag playlists from their menus and filter your Library by tag. | Yes | Yes | Library organization |

## UI & navigation

| Patch | What it does | Default | In build | Behavior |
|---|---|:---:|:---:|---|
| Change start page | Lets you choose which page opens when you launch the app. | Yes | Yes | Start screen |
| Navigation bar | Lets you customize the top toolbar and bottom bar, including hiding the Upgrade button. | Yes | Yes | Navigation |
| Custom branding | Lets you change the app’s name and icon. | Yes | Yes | App identity |
| Change header | Lets you change the logo in the upper left corner. | Yes | Yes | Header logo |
| Theme | Lets you change the app’s foreground and background colors. | Yes | Yes | Theme colors |
| Custom font | Lets you use the system font or load a TTF or OTF font of your own. | Yes | Yes | Typography |
| Glass menus | Can blur the content behind menus for a frosted-glass effect on Android 12 or later. | Yes | Yes | Menu appearance |
| Gradient effects | Lets you turn off color gradients in the player, Home tab and album or playlist headers. | Yes | Yes | Backgrounds |
| Hide layout components | Lets you hide selected elements of the app’s general layout. | Yes | Yes | Layout cleanup |
| Settings menu filter | Lets you hide entries in the standard settings screen by their displayed names. | Yes | Yes | Settings cleanup |
| Settings assistant | Lets you describe a change in plain language so Gemini Nano or a downloaded model can find the relevant settings. | Yes | Yes | Settings search |
| Hide music action buttons | Lets you hide action buttons below the player. | Yes | Yes | Player controls |
| Hide flyout menu components | Lets you remove individual commands from the player and queue menus. | Yes | Yes | Menu cleanup |
| Disable swipe to change track | Lets you disable left and right swipes that change tracks in the player or miniplayer. | Yes | Yes | Swipe controls |
| Animated artwork | Can display animated artwork from Spotify, Apple Music or Yandex Music and add glass-style buttons or square artwork corners. | Yes | Yes | Player artwork |
| Apple Music player | Can stretch artwork across the full width of the player at the top. | Yes | Yes | Player layout |
| Disable auto captions | Lets you stop captions from turning on automatically. | Yes | Yes | Captions |
| Change miniplayer color | Lets you match the full player’s background or pick a custom miniplayer color. | Yes | Yes | Miniplayer color |
| Enable forced miniplayer | Can force the miniplayer to appear when switching between videos, podcasts and songs. | Yes | Yes | Miniplayer visibility |
| Enable swipe to dismiss miniplayer | Lets you dismiss the miniplayer by swiping down. | Yes | Yes | Miniplayer gesture |
| Miniplayer previous and next buttons | Can add previous and next buttons to the miniplayer. | Yes | Yes | Track controls |
| Force portrait orientation | Can keep the app upright in portrait mode when you turn the device sideways. | Yes | Yes | Screen rotation |
| Player view count | Can show a song’s or video’s view count next to the like button. | Yes | Yes | View counts |
| Media notification controls | Lets you disable seeking or track changes through the media notification and headphone controls. | Yes | Yes | Remote controls |
| App refresh rate | Lets you change the display refresh rate used by the app. | Yes | Yes | Screen refresh |
| Open system share sheet | Can open Android’s share menu every time you share. | Yes | Yes | Sharing |
| Video effects | Lets you adjust video colors or apply effects such as black and white. | Yes | Yes | Video appearance |

## Integrations

| Patch | What it does | Default | In build | Behavior |
|---|---|:---:|:---:|---|
| Casting | Adds an ad-free Cast option and can stream audio to Sonos or other UPnP speakers on the same Wi-Fi network. | Yes | Yes | Speaker playback |
| Discord Rich Presence | Can display the song or video you’re playing on your Discord profile. | Yes | Yes | Discord status |
| Scrobbling | Can send the tracks you play to Last.fm or ListenBrainz. | Yes | Yes | Listening history |
| Android Auto | Bypasses certificate checks to restore Home recommendations, Library collections and podcasts in Android Auto. | Yes | Yes | Android Auto browsing |
| Gemini support for Android Auto | Lets you ask Gemini to play music in Morphe Music through Android Auto. | Yes | Yes | Car voice control |
| Android Auto third-party apps | Allows third-party car apps to browse Home and Library, which also gives any installed app browsing access. | Yes | Yes | Third-party car apps |
| Ask Music | Adds a toolbar button to ask an AI service of your choice to find songs, create playlists or explain lyrics. | Yes | Yes | Music discovery |
| Jam queue sharing | Lets others share the host’s queue and playback controls through an authenticated Jam connection on a non-root installation. | Yes | Yes | Shared queue |
| SoundProof | Can skip tracks by artists the SoundProof community has flagged as AI-generated. | Yes | Yes | Artist filtering |
| Third-party lyrics | Adds lyrics from outside providers with word-by-word highlighting, translations, pronunciation guides and sharing. | Yes | Yes | Synced lyrics |
| Return YouTube Dislike | Can show track dislike totals supplied by Return YouTube Dislike. | Yes | Yes | Dislike counts |
| Share links of other music services | Adds a share-menu button to copy matching Spotify, Apple Music, Deezer or TIDAL links using external lookups. | Yes | Yes | Cross-service sharing |

## Network & privacy

| Patch | What it does | Default | In build | Behavior |
|---|---|:---:|:---:|---|
| Sanitize sharing links | Removes tracking parameters from the links you share. | Yes | Yes | Link privacy |
| Check watch history domain name resolution | Checks whether your DNS server is blocking the address needed to save watch history. | Yes | Yes | History diagnostics |
| GmsCore support | Changes the package name and lets the app use a GmsCore replacement for Google services without root. | Yes | Yes | Non-root sign-in |
| PoToken provider | Lets the app request a playback token from a separate token provider app. | Yes | Yes | Playback tokens |
| Disable QUIC protocol | Lets you turn off the QUIC network protocol. | Yes | Yes | Connection settings |
| Spoof video streams | Lets the app request streams as a different client to work around playback problems. | Yes | Yes | Playback compatibility |

## Misc

| Patch | What it does | Default | In build | Behavior |
|---|---|:---:|:---:|---|
| Remove viewer discretion dialog | Can accept the viewer warning automatically while leaving age restrictions in place. | Yes | Yes | Warning prompts |
| Enable debugging | Adds debugging options and lets you copy Morphe logs to the clipboard. | Yes | Yes | Troubleshooting |
| Spoof app version | Lets the app behave as though you were using an older release. | Yes | Yes | Version compatibility |

## Limits and things to check

- **Premium** — Hiding ads, background playback, audio-only mode and song/video switching change the client. None of the listed patches grants a paid account. Themes, queue controls, lyrics, diagnostics and integrations add conveniences. Volume controls and video quality settings offer no guarantee of higher-bitrate audio.
- **Downloads** — Check that a saved track plays offline. External downloads depend on a working downloader, and Smart downloads can remove tracks you stop playing. The list provides no assurance of official Premium offline access.
- **Casting and account access** — Test your receiver separately. Sonos and UPnP streaming need the same Wi-Fi network. For this non-root setup, check MicroG-RE if sign-in or account features fail. DNS blocking can also interrupt history.
- **Compatibility and privacy** — Glass menus require Android 12 or later. Third-party Android Auto browsing can expose Home and Library to any installed app. Cross-service link lookups can send the song title and artist to Apple Music, Deezer or ListenBrainz.
