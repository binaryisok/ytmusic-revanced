# YouTube Music patch audit

**75 default selections for 9.35.54.** The package filter alone returns 83 names. Excluding five universal entries leaves 78 entries explicitly listing this version. Three are disabled by default. The other 75 match the count in `list-versions`. The table and JSON describe that set.

## Evidence boundary

I used the patch catalog and its descriptions. The assignment forbids placing APKs in the output directory and writing anywhere else, so I kept both tool downloads here and skipped the unsigned APK run. I had no build result JSON. Inclusion is inferred from defaults and the assignment’s 75-patch target. This audit cannot verify individual patch successes, runtime settings, installation, launch or service availability. The checks suggested in the table are based on the stated dependencies and limitations.

## Repository check

The [build script](https://github.com/binaryisok/ytmusic-revanced/blob/HEAD/scripts/build.sh) explicitly requests **Disable Play Store updates** using `-e`. That universal patch is off by default and raises the version code to discourage updates. The script therefore requests one extra selection beyond the 75. Its comment mentions two extras but the array contains one. Only the result from a specific run could establish whether that extra applied.

```text
$ curl -fsSL https://raw.githubusercontent.com/binaryisok/ytmusic-revanced/HEAD/README.md > readme
$ head -7 readme
# ytmusic-revanced

Reproducible, CI-built patched YouTube Music for **non-root** Android.

- Patching engine: [Morphe](https://github.com/MorpheApp/morphe-patches) (the live successor to ReVanced Patches, which has been DMCA-blocked on GitHub since 2026-03-24).
- Google-account support on a non-root device: [MicroG-RE](https://github.com/MorpheApp/MicroG-RE).
- Target device: OnePlus 9 Pro (`arm64-v8a`), Android 11+. A universal build (arm64-v8a + x86_64) is also produced so the same artifact can be installed on an emulator.
$ curl -fsSL https://raw.githubusercontent.com/binaryisok/ytmusic-revanced/HEAD/scripts/build.sh > build
$ sed -n '16p;27,31p;63,67p' build
BASE_VERSION="${BASE_VERSION:-9.35.54}"
# Patches enabled on top of the defaults. Default-enabled set already covers the
# 75 compatible patches; these two are off by default and matter for a sideloaded app.
EXTRA_PATCHES=(
  "Disable Play Store updates"
)
  local res="$OUT/patch-result-$label.json"
  echo "== patching $label"
  local args=(patch "$in" -p "$MPP" -o "$out" --unsigned -r "$res")
  for p in "${EXTRA_PATCHES[@]}"; do args+=(-e "$p"); done
  java -jar "$JAR" "${args[@]}" | tail -3

```

## Toolchain and catalog

Commands ran in the output directory. The downloaded tools and intermediate text files were temporary. To repeat the checks, run the commands in order in a scratch directory. The listing excerpts below preserve CLI output.

```text
$ pwd
/data/work/ytm-out/patches
$ java -version
openjdk version "21.0.12.1" 2026-08-18
OpenJDK Runtime Environment (build 21.0.12.1+1-1-deb13u1-Debian)
OpenJDK 64-Bit Server VM (build 21.0.12.1+1-1-deb13u1-Debian, mixed mode, sharing)
$ export HOME=$PWD TMPDIR=$PWD XDG_CACHE_HOME=$PWD/.cache
$ curl -fL -sS -o morphe-desktop.jar https://github.com/MorpheApp/morphe-desktop/releases/download/v2.8.0/morphe-desktop-2.8.0-all.jar
$ curl -fLsS -o patches-2.7.0.mpp https://github.com/MorpheApp/morphe-patches/releases/download/v2.7.0/patches-2.7.0.mpp
$ sha256sum *.jar *.mpp
75553a93e8fe8e12032a0e0ce1129191a8acd6e8198362e43dc2611214e5ead0  morphe-desktop.jar
4675b30ebb182f081ef9ca307588721b3b9d56f1de9eb8bb11a4b059676cc5dc  patches-2.7.0.mpp
$ export JAVA_TOOL_OPTIONS="-XX:-UsePerfData -Duser.home=$PWD -Djava.io.tmpdir=$PWD"
$ java -jar morphe-desktop.jar list-patches --patches patches-2.7.0.mpp > all-patches.txt
$ wc -l all-patches.txt
1640 all-patches.txt
$ grep -c '^Name:' all-patches.txt
328
$ java -jar morphe-desktop.jar list-versions --patches patches-2.7.0.mpp > versions
$ head -5 versions
INFO: Morphe data root: /data/work/ytm-out/patches/morphe-data (JAR-adjacent)
INFO: Package name: com.google.android.apps.youtube.music
Most common compatible versions:
	9.35.54 (75 patches)
	9.15.51 (75 patches)

```

The standalone help probe reported a missing argument. The actual listing commands supplied it.

```text
$ java -jar morphe-desktop.jar list-patches --help
Missing required option: '--patches=<patchesFile>'
Usage: morphe-desktop list-patches [-diopuvx] [--prerelease] [-f=<packageName>]
                                   [--out=<outputFile>]
                                   --patches=<patchesFile>...
                                   [--patches=<patchesFile>...]...
```

```text
$ unset JAVA_TOOL_OPTIONS
$ java -XX:-UsePerfData -Duser.home=$PWD -Djava.io.tmpdir=$PWD -jar morphe-desktop.jar list-patches --patches patches-2.7.0.mpp -f com.google.android.apps.youtube.music > inclusive
$ java -XX:-UsePerfData -Duser.home=$PWD -Djava.io.tmpdir=$PWD -jar morphe-desktop.jar list-patches --patches patches-2.7.0.mpp -f com.google.android.apps.youtube.music -p -v --with-universal-patches=false > music
$ head -26 inclusive
INFO: Morphe data root: /data/work/ytm-out/patches/morphe-data (JAR-adjacent)
INFO: Index: 0
Name: Clone app
Description: Changes the app package name to allow installing the same app multiple times. By default ".morphe" is appended to the package name. Each cloned install must use a unique package name. Cloning does not work with all apps and using this patch may cause app crashes or other unexpected behavior.
Enabled: false

Index: 1
Name: Change installer source
Description: Spoofs the installer source so the app appears to be installed from an app store.
Enabled: false

Index: 2
Name: Override certificate pinning
Description: Overrides certificate pinning, allowing to inspect traffic via a proxy.
Enabled: false

Index: 3
Name: Spoof signature
Description: Spoofs the package signature of the original APK.
Enabled: false

Index: 4
Name: Disable Play Store updates
Description: Disables Play Store updates by setting the version code to the maximum allowed. This patch may cause unexpected issues with some apps and does not work if the app is installed by root mounting
Enabled: false

$ head -10 music
INFO: Morphe data root: /data/work/ytm-out/patches/morphe-data (JAR-adjacent)
INFO: Index: 5
Name: Hide ads
Description: Adds options to hide fullscreen ads, Premium promotions and video ads.
Enabled: true
Compatible packages:
	Package name: com.google.android.apps.youtube.music
	Compatible versions:
		9.35.54
		9.15.51
$ grep '^Enabled' music |sort|uniq -c
      3 Enabled: false
     75 Enabled: true

```

## Validation

I assigned groups and behavior labels manually and rewrote the CLI descriptions in plain English. The following test compares both deliverables with the filtered catalog. Run it alongside the two deliverables and the CLI outputs above.

```bash
python3 - <<'PY'
import json,re,collections,pathlib
read=lambda p:pathlib.Path(p).read_text()
data=json.loads(read('patches.json'))
blocks=read('music').split('Index: ')[1:]
names=lambda s:re.findall(r'^Name: (.+)$',s,re.M)
assert all('Package name: com.google.android.apps.youtube.music\n' in b and '\n\t\t9.35.54\n' in b for b in blocks)
expected={names(b)[0] for b in blocks if 'Enabled: true' in b}
assert len(expected)==len(data)==len(set(x['name'] for x in data))==75
assert expected=={x['name'] for x in data}=={names(b)[0] for b in read('inclusive').split('Index: ')[1:] if 'Enabled: true' in b}
assert '9.35.54 (75 patches)' in read('versions').split('\n\n')[0]
assert all(set(x)=={'name','description','default_enabled','group'} and x['default_enabled'] is True and x['description'].endswith('.') for x in data)
rows=[]
for line in read('patches.md').splitlines():
 if line.startswith('## '): group=line[3:]
 if line.startswith('| ') and not line.startswith('| Patch |'):
  n,d,e,a,b=line[2:-2].split(' | ')
  assert e==a=='Yes' and b
  rows.append((n,d,group))
assert rows==[(x['name'],x['description'],x['group']) for x in data]
print('With universal patches:',len(names(read('inclusive'))))
print('Music 9.35.54:',len(blocks),'Default:',len(expected))
print('Off by default:',', '.join(sorted(set(names(read('music')))-expected)))
print('Universal:',', '.join(names(read('inclusive'))[:5]))
print('Markdown rows:',len(rows),'JSON records:',len(data),'Unique default names:',len(expected))
for g,c in collections.Counter(x['group'] for x in data).items(): print(g,c)
print('PASS')
PY
```

Actual output

```text
With universal patches: 83
Music 9.35.54: 78 Default: 75
Off by default: Manual song replacement, Network proxy, Open other music player links
Universal: Clone app, Change installer source, Override certificate pinning, Spoof signature, Disable Play Store updates
Markdown rows: 75 JSON records: 75 Unique default names: 75
Playback & audio 22
Ads & promos 2
Downloads & library 3
UI & navigation 27
Integrations 12
Network & privacy 6
Misc 3
PASS
```

## Source descriptions

The following extract includes the three disabled options for comparison. Match rows by exact patch name.

```text
$ grep -E '^Name:|^Description:|^Enabled:' music
Name: Hide ads
Description: Adds options to hide fullscreen ads, Premium promotions and video ads.
Enabled: true
Name: Ask Music
Description: Adds a button to the toolbar that opens a chat with an AI of your choice, which finds songs, makes playlists and explains lyrics.
Enabled: true
Name: Disable audio ducking
Description: Adds an option to keep the volume unchanged when another app plays a short sound, such as a notification.
Enabled: true
Name: No automatic mix
Description: Adds an option to play a single song without filling the queue with a mix. The mix becomes autoplay songs instead, so the autoplay setting decides whether it plays.
Enabled: true
Name: Casting
Description: Adds an option to cast without ads to Cast devices, and to stream the audio to Sonos and other UPnP speakers on the same Wi-Fi network, from the Cast button.
Enabled: true
Name: Crossfade
Description: Adds a true dual-player crossfade between consecutive tracks.
Enabled: true
Name: Remove viewer discretion dialog
Description: Adds an option to remove the dialog that appears when opening a video that has been age-restricted by accepting it automatically. This does not bypass the age restriction.
Enabled: true
Name: Discord Rich Presence
Description: Adds an option to show the playing song or video on your Discord profile.
Enabled: true
Name: Disable dislike redirection
Description: Adds an option to prevent skipping to the next track when the dislike button is pressed.
Enabled: true
Name: Downloads
Description: Adds support to download songs, albums, and playlists using the in-app download button, either inside YouTube Music or with an external downloader app, and exports songs and videos saved by the app to the device.
Enabled: true
Name: Smart downloads
Description: Adds an option to automatically download the songs that are played often, and to remove them when they are no longer played.
Enabled: true
Name: Jam queue sharing
Description: Shares the host queue and playback controls through an authenticated Jam bridge. Root installation is not supported.
Enabled: true
Name: Queue likes filter
Description: Adds an option to remove songs with few likes from auto-generated mixes and radio, using the like counts of Return YouTube Dislike. Playlists and albums are left unchanged.
Enabled: true
Name: A-B loop
Description: Adds an option to loop part of a song by long-pressing the seekbar to set the loop start and end.
Enabled: true
Name: Pause when muted
Description: Adds an option to pause playback when the system volume is muted, and to resume it when the volume is raised.
Enabled: true
Name: Playlist track tap action
Description: Adds an option to play only the tapped track of a playlist or album, or to add it to the queue, instead of replacing the queue with the whole playlist.
Enabled: true
Name: Remember repeat state
Description: Adds an option to remember the repeat state when playing a new track or playlist.
Enabled: true
Name: Shuffle only unplayed album tracks
Description: Adds an option to shuffle only the album tracks that have not played yet when shuffle is turned on during an album.
Enabled: true
Name: Remember shuffle state
Description: Adds an option to remember the shuffle state when playing a new track or playlist.
Enabled: true
Name: Scrobbling
Description: Adds options to add played tracks to Last.fm and ListenBrainz.
Enabled: true
Name: SoundProof
Description: Adds an option to skip tracks of artists reported as AI in the SoundProof community database.
Enabled: true
Name: Save start time
Description: Adds an option to set a custom start time for each song, which is used whenever the song plays again.
Enabled: true
Name: Disable swipe to change track
Description: Adds options to disable changing the track by swiping left or right on the player or the miniplayer.
Enabled: true
Name: Animated artwork
Description: Adds options to show the animated artwork of Spotify (Canvas), Apple Music and Yandex Music (video shots) in the player, to show the player action buttons with a glass style, and to show the album art of the player with square corners.
Enabled: true
Name: Apple Music player
Description: Adds an option to show song artwork edge to edge at the top of the player, like the Apple Music player.
Enabled: true
Name: Custom branding
Description: Adds options to change the app icon and app name. For mounted (root) installations the branding is applied while patching, because it cannot be changed from the app settings.
Enabled: true
Name: Change header
Description: Adds an option to change the header logo in the top left corner of the app.
Enabled: true
Name: Hide music action buttons
Description: Adds options to hide action buttons under the player.
Enabled: true
Name: Navigation bar
Description: Adds options to hide and change the bottom navigation bar (such as the Upgrade button) and the upper navigation toolbar.
Enabled: true
Name: Disable auto captions
Description: Adds an option to disable captions from being automatically enabled.
Enabled: true
Name: Custom font
Description: Adds an option to show the app with the device system font or a custom TTF or OTF font file instead of YouTube Sans.
Enabled: true
Name: Glass menus
Description: Adds an option to show the menus as frosted glass, with the content behind the menu blurred. This patch works on Android 12 and newer.
Enabled: true
Name: Gradient effects
Description: Adds options to disable gradient background effects in the player, Home tab, and playlist or album headers.
Enabled: true
Name: Hide flyout menu components
Description: Adds options to hide individual items from the player and queue flyout menus.
Enabled: true
Name: Hide layout components
Description: Adds options to hide general layout components.
Enabled: true
Name: Settings menu filter
Description: Adds an option to hide items on the standard YouTube Music settings screen by their visible name.
Enabled: true
Name: Third-party lyrics
Description: Adds synced lyrics from 20+ providers with word-sync karaoke, translation, romanization, ruby, fullscreen, sharing and offline dictionaries.
Enabled: true
Name: Change miniplayer color
Description: Adds options to change the miniplayer background color to match the fullscreen player or to a custom color.
Enabled: true
Name: Enable forced miniplayer
Description: Adds an option to enable forced miniplayer when switching between music videos, podcasts, or songs.
Enabled: true
Name: Enable swipe to dismiss miniplayer
Description: Adds an option to enable dismissing the miniplayer by swiping down on it.
Enabled: true
Name: Miniplayer previous and next buttons
Description: Adds options to show previous and next track buttons in the miniplayer.
Enabled: true
Name: Force portrait orientation
Description: Adds an option to keep the app in portrait orientation when the device is rotated.
Enabled: true
Name: Playlist tags
Description: Adds an option to tag playlists from their menu, and to filter the Library playlists by tag.
Enabled: true
Name: Return YouTube Dislike
Description: Adds an option to show the dislike count of tracks with Return YouTube Dislike.
Enabled: true
Name: SponsorBlock
Description: Adds options to enable and configure SponsorBlock, which can skip non-music segments.
Enabled: true
Name: Change start page
Description: Adds an option to set which page the app opens in instead of the homepage.
Enabled: true
Name: Theme
Description: Adds options for theming, and settings to change the app foreground and background colors.
Enabled: true
Name: Player view count
Description: Adds an option to show the view count of the song or video before the like button of the player.
Enabled: true
Name: Play album songs
Description: Adds an option to play the songs of albums instead of their music videos.
Enabled: true
Name: Gemini support for Android Auto
Description: Adds support for Gemini voice requests in Android Auto, such as "Hey Google, play ... on Morphe Music".
Enabled: true
Name: Android Auto
Description: Bypasses certificate checks and restores YouTube Music Home recommendations, Library collections, and podcasts in Android Auto.
Enabled: true
Name: Android Auto third-party apps
Description: Allows third-party Android Auto apps, such as DriveDeck, Gearslip, AARE and Flywheel, to browse Home and Library. Any installed app can then browse YouTube Music.
Enabled: true
Name: Settings assistant
Description: Adds AI search to the settings search: describe what you want to do, and on-device Gemini Nano or a downloaded AI model finds the settings.
Enabled: true
Name: Enable exclusive audio playback
Description: Enables the option to play audio without video.
Enabled: true
Name: Enable audio/video switch
Description: Adds an option to switch between the song and the music video of a track without YouTube Music Premium, and for tracks the app has no other version for.
Enabled: true
Name: Remove background playback restrictions
Description: Removes restrictions on background playback, including playing kids videos in the background.
Enabled: true
Name: Enable debugging
Description: Adds options for debugging and exporting Morphe logs to the clipboard.
Enabled: true
Name: Check watch history domain name resolution
Description: Checks if the device DNS server is preventing user watch history from being saved.
Enabled: true
Name: GmsCore support
Description: Allows the app to work without root by using a different package name when patched using a GmsCore instead of Google Play Services.
Enabled: true
Name: Media notification controls
Description: Adds options to disable the seekbar and previous/next buttons in the media notification and headphone controls.
Enabled: true
Name: Open other music player links
Description: Opens Spotify, Apple Music, Deezer and TIDAL song, album, artist and playlist links in YouTube Music. The links must be turned on in the "Open by default" settings of the app. Root installation is not supported.
Enabled: false
Name: Share links of other music services
Description: Adds a button to the system share sheet of songs that copies the Spotify, Apple Music, Deezer or TIDAL link of the song. The title and artist are sent to Apple Music or Deezer to find their link, and to ListenBrainz to find the Spotify link.
Enabled: true
Name: PoToken provider
Description: Adds option to get PoToken using an external PoToken minter app.
Enabled: true
Name: Sanitize sharing links
Description: Removes the tracking query parameters from shared links.
Enabled: true
Name: Network proxy
Description: Adds settings to route supported network requests through an HTTP or HTTPS proxy. Including this patch may cause connectivity problems on certain devices
Enabled: false
Name: Disable QUIC protocol
Description: Adds an option to disable QUIC (Quick UDP Internet Connections) network protocol.
Enabled: true
Name: App refresh rate
Description: Adds an option to change the app refresh rate.
Enabled: true
Name: Open system share sheet
Description: Adds an option to always open the system share sheet instead of the in-app share sheet.
Enabled: true
Name: Manual song replacement
Description: Adds an option to replace songs of playlists with another song or video, using a YouTube or YouTube Music link.
Enabled: false
Name: Spoof video streams
Description: Adds options to spoof the client video streams to fix playback.
Enabled: true
Name: Spoof app version
Description: Adds an option to trick the app into thinking you are running an older version.
Enabled: true
Name: Disable DRC audio
Description: Adds options to disable DRC (Dynamic Range Compression) audio and loudness normalization.
Enabled: true
Name: Force original audio
Description: Adds an option to always use the original audio track.
Enabled: true
Name: Skip silence
Description: Adds an option to automatically skip silent pauses in audio playback.
Enabled: true
Name: Smart loudness control
Description: Adds an option to change the loudness target of loudness normalization from the player menu, and to raise the volume of quiet tracks.
Enabled: true
Name: Video effects
Description: Adds an option to change the colors of videos or add visual effects, such as black and white.
Enabled: true
Name: Remember video quality
Description: Adds options to set default video qualities and remember the last selected video quality.
Enabled: true
Name: Playback speed
Description: Adds options to change the playback speed and pitch of tracks.
Enabled: true
```
