import $L from '@enact/i18n/$L';
import BodyText from '@enact/sandstone/BodyText';
import Button from '@enact/sandstone/Button';
import ImageItem from '@enact/sandstone/ImageItem';
import {Header, Panel} from '@enact/sandstone/Panels';
import {Tab, TabLayout} from '@enact/sandstone/TabLayout';
import {VirtualGridList} from '@enact/sandstone/VirtualList';
import ri from '@enact/ui/resolution';
import PropTypes from 'prop-types';
import {useEffect, useState} from 'react';

import noCover from '../assets/no-cover.svg';

import {getCover, getDetails, getSongs, getTitle, watchDevices} from './indexer';

const SongList = ({device, onPlay}) => {
	const [songs, setSongs] = useState(null);
	const {audioCount, uri} = device;

	// The indexer's count changes when it has found or lost songs.
	useEffect(() => getSongs(uri, setSongs), [audioCount, uri]);

	if (!songs) return null;
	if (songs.length === 0) {
		return <BodyText centered>{$L('No audio files found')}</BodyText>;
	}

	const renderItem = ({index, ...rest}) => (
		<ImageItem
			{...rest}
			label={getDetails(songs[index])}
			onClick={() => onPlay(songs, index)}
			placeholder={noCover}
			src={getCover(songs[index]) || noCover}
		>
			{getTitle(songs[index])}
		</ImageItem>
	);

	return (
		<VirtualGridList
			dataSize={songs.length}
			direction="vertical"
			itemRenderer={renderItem}
			itemSize={{minWidth: ri.scale(500), minHeight: ri.scale(560)}}
		/>
	);
};

SongList.propTypes = {
	device: PropTypes.object.isRequired,
	onPlay: PropTypes.func.isRequired
};

const ListPanel = ({currentSong, onPlay, onShowPlayer, ...rest}) => {
	const [devices, setDevices] = useState([]);

	useEffect(() => watchDevices(setDevices), []);

	return (
		<Panel {...rest}>
			<Header title={$L('Audio Player')}>
				{currentSong ? (
					<Button icon="music" onClick={onShowPlayer} slot="slotAfter">{$L('Now playing')}</Button>
				) : null}
			</Header>
			{devices.length > 0 ? (
				<TabLayout>
					{devices.map((device) => (
						<Tab
							icon={device.uri.startsWith('storage') ? 'folder' : 'usb'}
							key={device.uri}
							title={device.name || device.uri}
						>
							<SongList device={device} onPlay={onPlay} />
						</Tab>
					))}
				</TabLayout>
			) : <BodyText centered>{$L('No storage device found')}</BodyText>}
		</Panel>
	);
};

ListPanel.propTypes = {
	onPlay: PropTypes.func.isRequired,
	onShowPlayer: PropTypes.func.isRequired,
	currentSong: PropTypes.object
};

export default ListPanel;
