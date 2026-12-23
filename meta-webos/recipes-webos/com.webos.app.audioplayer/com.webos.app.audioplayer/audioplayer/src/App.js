import {Panels} from '@enact/sandstone/Panels';
import ThemeDecorator from '@enact/sandstone/ThemeDecorator';
import {useCallback, useEffect, useRef, useState} from 'react';

import {getMetadata, getUrl} from './indexer';
import ListPanel from './ListPanel';
import PlayerPanel from './PlayerPanel';

const LIST = 0;
const PLAYER = 1;

// How long the message about a broken file shows before the next song starts.
const FAILURE_TIME = 3000;

const getLaunchSongs = () => {
	try {
		const {audioList, index = 0} = JSON.parse(window.PalmSystem.launchParams) || {};
		const songs = audioList && audioList.results || [];
		return songs.length > 0 ? {songs, index: songs[index] ? index : 0} : null;
	} catch (e) {
		return null;
	}
};

const App = (props) => {
	const audio = useRef(null);
	const [panel, setPanel] = useState(LIST);
	// "turn" makes the same song start again when it is chosen again.
	const [{songs, index, turn}, setPlaylist] = useState({songs: [], index: -1, turn: 0});
	const [metadata, setMetadata] = useState({});
	const [playing, setPlaying] = useState(false);
	const [failed, setFailed] = useState(false);
	const [time, setTime] = useState(0);
	const [duration, setDuration] = useState(0);
	const [repeat, setRepeat] = useState('none');

	const song = songs[index];

	const play = useCallback((newSongs, newIndex) => {
		setPlaylist((last) => ({songs: newSongs, index: newIndex, turn: last.turn + 1}));
		setPanel(PLAYER);
	}, []);

	const step = useCallback((offset) => {
		setPlaylist((last) => ({
			...last,
			index: (last.index + offset + last.songs.length) % last.songs.length,
			turn: last.turn + 1
		}));
	}, []);

	useEffect(() => {
		const onLaunch = () => {
			const launch = getLaunchSongs();
			if (launch) play(launch.songs, launch.index);
		};
		const onLocaleChange = () => window.location.reload();

		onLaunch();
		document.addEventListener('webOSRelaunch', onLaunch);
		document.addEventListener('webOSLocaleChange', onLocaleChange);
		return () => {
			document.removeEventListener('webOSRelaunch', onLaunch);
			document.removeEventListener('webOSLocaleChange', onLocaleChange);
		};
	}, [play]);

	useEffect(() => {
		if (!song) return;
		setMetadata({});
		setFailed(false);
		setTime(0);
		setDuration(0);
		audio.current.src = getUrl(song);
		// A failure is reported by the error event as well.
		audio.current.play().catch(() => {});
		return song.uri ? getMetadata(song.uri, setMetadata) : null;
	}, [song, turn]);

	const hasNext = index < songs.length - 1 || (repeat === 'all' && songs.length > 1);

	useEffect(() => {
		if (!failed || !hasNext) return;
		const timer = setTimeout(() => step(1), FAILURE_TIME);
		return () => clearTimeout(timer);
	}, [failed, hasNext, step]);

	const togglePlay = useCallback(() => {
		if (audio.current.paused) {
			audio.current.play().catch(() => {});
		} else {
			audio.current.pause();
		}
	}, []);

	const seek = useCallback((seconds) => {
		audio.current.currentTime = seconds;
		setTime(seconds);
	}, []);

	useEffect(() => {
		const onKeyDown = ({keyCode}) => {
			if (!song) return;
			switch (keyCode) {
				case 415: // Play
					audio.current.play().catch(() => {});
					break;
				case 19: // Pause
				case 413: // Stop
					audio.current.pause();
					break;
				case 179: // Play/Pause
					togglePlay();
					break;
				case 176: // Next
					step(1);
					break;
				case 177: // Previous
					step(-1);
					break;
				default:
			}
		};
		document.addEventListener('keydown', onKeyDown);
		return () => document.removeEventListener('keydown', onKeyDown);
	}, [song, step, togglePlay]);

	const handleEnded = () => {
		if (repeat === 'one') {
			seek(0);
			audio.current.play().catch(() => {});
		} else if (repeat === 'all' || index < songs.length - 1) {
			step(1);
		}
	};

	const handleClose = () => window.close();

	return (
		<div {...props}>
			<audio
				ref={audio}
				onDurationChange={() => setDuration(audio.current.duration)}
				onEnded={handleEnded}
				onError={() => setFailed(true)}
				onPause={() => setPlaying(false)}
				onPlay={() => setPlaying(true)}
				onTimeUpdate={() => setTime(audio.current.currentTime)}
			/>
			<Panels index={panel} onBack={() => setPanel(LIST)} onClose={handleClose}>
				<ListPanel
					currentSong={song}
					onPlay={play}
					onShowPlayer={() => setPanel(PLAYER)}
				/>
				<PlayerPanel
					duration={duration}
					failed={failed}
					onNext={() => step(1)}
					onPrevious={() => step(-1)}
					onRepeat={setRepeat}
					onSeek={seek}
					onTogglePlay={togglePlay}
					playing={playing}
					position={index + 1}
					repeat={repeat}
					song={{...song, ...metadata}}
					time={time}
					total={songs.length}
				/>
			</Panels>
		</div>
	);
};

export default ThemeDecorator(App);
