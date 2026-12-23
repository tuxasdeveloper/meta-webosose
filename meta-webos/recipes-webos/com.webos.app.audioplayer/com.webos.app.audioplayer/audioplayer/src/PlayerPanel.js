import $L from '@enact/i18n/$L';
import BodyText from '@enact/sandstone/BodyText';
import Button from '@enact/sandstone/Button';
import Heading from '@enact/sandstone/Heading';
import Image from '@enact/sandstone/Image';
import {Header, Panel} from '@enact/sandstone/Panels';
import Slider from '@enact/sandstone/Slider';
import PropTypes from 'prop-types';

import noCover from '../assets/no-cover.svg';

import {getCover, getTitle} from './indexer';

import css from './PlayerPanel.module.less';

const REPEAT = {
	none: {icon: 'repeatnone', next: 'all'},
	all: {icon: 'repeatall', next: 'one'},
	one: {icon: 'repeatone', next: 'none'}
};

const twoDigits = (number) => String(number).padStart(2, '0');

const formatTime = (seconds) => {
	const whole = Number.isFinite(seconds) ? Math.floor(seconds) : 0;
	const hours = Math.floor(whole / 3600);
	const rest = twoDigits(Math.floor(whole / 60) % 60) + ':' + twoDigits(whole % 60);
	return hours > 0 ? hours + ':' + rest : rest;
};

const PlayerPanel = ({
	duration, failed, onNext, onPrevious, onRepeat, onSeek, onTogglePlay,
	playing, position, repeat, song, time, total, ...rest
}) => {
	const length = Number.isFinite(duration) ? Math.floor(duration) : 0;

	return (
		<Panel {...rest}>
			<Header title={$L('Now playing')} subtitle={total > 1 ? position + ' / ' + total : ''} />
			<div className={css.player}>
				<div className={css.song}>
					<Image className={css.cover} placeholder={noCover} sizing="fit" src={getCover(song) || noCover} />
					<div className={css.text}>
						<Heading size="large">{getTitle(song)}</Heading>
						<BodyText noWrap>{song.artist}</BodyText>
						<BodyText noWrap size="small">{song.album}</BodyText>
						{failed ? <BodyText>{$L('This file cannot be played.')}</BodyText> : null}
					</div>
				</div>
				<div className={css.progress}>
					<span>{formatTime(time)}</span>
					<Slider
						aria-label={$L('Position')}
						className={css.slider}
						disabled={length === 0}
						knobStep={5}
						max={Math.max(length, 1)}
						min={0}
						onChange={({value}) => onSeek(value)}
						value={Math.min(Math.floor(time), Math.max(length, 1))}
					/>
					<span>{formatTime(length)}</span>
				</div>
				<div className={css.controls}>
					<Button
						aria-label={$L('Previous')}
						disabled={total < 2}
						icon="jumpbackward"
						onClick={onPrevious}
						size="large"
					/>
					<Button
						aria-label={playing ? $L('Pause') : $L('Play')}
						className="spottable-default"
						disabled={failed}
						icon={playing ? 'pause' : 'play'}
						onClick={onTogglePlay}
						size="large"
					/>
					<Button
						aria-label={$L('Next')}
						disabled={total < 2}
						icon="jumpforward"
						onClick={onNext}
						size="large"
					/>
					<Button
						aria-label={$L('Repeat')}
						icon={REPEAT[repeat].icon}
						onClick={() => onRepeat(REPEAT[repeat].next)}
						selected={repeat !== 'none'}
						size="large"
					/>
				</div>
			</div>
		</Panel>
	);
};

PlayerPanel.propTypes = {
	duration: PropTypes.number,
	failed: PropTypes.bool,
	onNext: PropTypes.func,
	onPrevious: PropTypes.func,
	onRepeat: PropTypes.func,
	onSeek: PropTypes.func,
	onTogglePlay: PropTypes.func,
	playing: PropTypes.bool,
	position: PropTypes.number,
	repeat: PropTypes.oneOf(['none', 'all', 'one']),
	song: PropTypes.object,
	time: PropTypes.number,
	total: PropTypes.number
};

export default PlayerPanel;
