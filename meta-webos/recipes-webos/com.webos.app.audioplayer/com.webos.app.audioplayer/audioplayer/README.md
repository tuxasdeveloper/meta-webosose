# Audio Player

Plays the audio files that the media indexer finds. It is the counterpart of
com.webos.app.videoplayer: the same framework (Enact with Sandstone), the same
two screens (a list for each storage device, and the player) and the same kind
of launch parameters:

    luna-send -n 1 luna://com.webos.service.applicationmanager/launch '{
      "id": "com.webos.app.audioplayer",
      "params": {
        "audioList": {
          "results": [{"file_path": "file:///media/multimedia/song.mp3",
                       "uri": "storage:///media/multimedia/media/multimedia/song.mp3"}],
          "count": 1
        },
        "index": 0
      }
    }'

`results` holds records of the indexer's getAudioList. The player starts with
the one at `index` (0 if it is left out) and goes on with the next ones. A
second launch replaces the list.

## Playing in the background

`enableBackgroundRun` in appinfo.json tells the web app manager not to pause
the app's media and scripts when another app comes to the front, so the music
goes on, also with the next song. It stops when the app is closed.

The web engine requests the audio focus of com.webos.service.audiofocusmanager
for every web app, so the music pauses when another app starts to play. It goes
on by itself if that was only a short interruption.
