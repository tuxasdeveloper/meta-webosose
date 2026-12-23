// The media indexer's Luna methods, and what its records mean.
import LS2Request from '@enact/webos/LS2Request';

const call = (method, parameters, onSuccess, onFailure) => {
	const request = new LS2Request();
	request.send({
		service: 'luna://com.webos.service.mediaindexer',
		method,
		parameters,
		subscribe: Boolean(parameters.subscribe),
		onSuccess,
		onFailure
	});
	return () => request.cancel();
};

const toPath = (song) => (song.file_path || '').replace(/^file:\/\//, '');

/** Reports the connected storage devices, now and after each change. */
const watchDevices = (onDevices) => call('getDeviceList', {subscribe: true}, ({pluginList = []}) => {
	const devices = [];
	pluginList.forEach(({deviceList = []}) => {
		deviceList.forEach((device) => device.available !== false && devices.push(device));
	});
	onDevices(devices);
}, () => onDevices([]));

/** Gets the songs on a device. */
const getSongs = (uri, onSongs) => call('getAudioList', {uri}, ({audioList}) => {
	const songs = audioList && audioList.results || [];
	// The indexer has no order, but the songs of an album do.
	onSongs(songs.sort((a, b) => toPath(a).localeCompare(toPath(b), 'en', {numeric: true})));
}, () => onSongs([]));

/** Gets all that is known about a song. */
const getMetadata = (uri, onMetadata) => call('getAudioMetadata', {uri}, ({metadata}) => {
	if (metadata) onMetadata(metadata);
});

/** The indexer gives plain paths, which may hold characters such as # or %. */
const pathToUrl = (path) => 'file://' + path.split('/').map(encodeURIComponent).join('/');

const getUrl = (song) => {
	const path = toPath(song);
	return path ? pathToUrl(path) : '';
};

const getTitle = (song) => (
	song.title || toPath(song).split('/').pop().replace(/\.[^.]*$/, '')
);

const getDetails = (song) => [song.artist, song.album].filter(Boolean).join(' - ');

/** The cover's address, or null: the indexer gives 0 for "none". */
const getCover = ({thumbnail}) => (
	typeof thumbnail === 'string' && thumbnail ? pathToUrl(thumbnail.replace(/^file:\/\//, '')) : null
);

export {
	getCover,
	getDetails,
	getMetadata,
	getSongs,
	getTitle,
	getUrl,
	watchDevices
};
