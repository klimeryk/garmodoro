using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.System as System;

import Toybox.Lang;

class GarmodoroView extends Ui.View {
	hidden var pomodoroSubtitle as String;
	hidden var shortBreakLabel as String;
	hidden var longBreakLabel as String;
	hidden var readyLabel as String;

	hidden var centerX as Float = 0.0;
	hidden var centerY as Float = 0.0;

	hidden var pomodoroOffset as Float = 5.0;
	hidden var captionOffset as Float = 0.0;
	hidden var readyLabelOffset as Float = 0.0;
	hidden var minutesOffset as Float = 0.0;
	hidden var timeOffset as Float = 0.0;

	hidden var lastHour as Number = -1;
	hidden var lastIs24Hour as Boolean = true;

	function initialize() {
		View.initialize();

		pomodoroSubtitle = Ui.loadResource( Rez.Strings.PomodoroSubtitle ) as String;
		shortBreakLabel = Ui.loadResource( Rez.Strings.ShortBreakLabel ) as String;
		longBreakLabel = Ui.loadResource( Rez.Strings.LongBreakLabel ) as String;
		readyLabel = Ui.loadResource( Rez.Strings.ReadyLabel ) as String;
	}

	function onLayout( dc ) {
		var height = dc.getHeight();
		centerX = dc.getWidth() / 2.0;
		centerY = height / 2.0;
		var mediumOffset = Gfx.getFontHeight( Gfx.FONT_MEDIUM );
		var mildOffset = Gfx.getFontHeight( Gfx.FONT_NUMBER_MILD );
		var screenShape = System.getDeviceSettings().screenShape;

		me.timeOffset = (height - mildOffset).toFloat();
		if ( System.SCREEN_SHAPE_RECTANGLE != screenShape ) {
			me.pomodoroOffset += mediumOffset;
			me.timeOffset -= 5.0;
		}

		me.readyLabelOffset = me.centerY - ( Gfx.getFontHeight( Gfx.FONT_LARGE ) / 2.0 );
		me.minutesOffset = me.centerY - ( Gfx.getFontHeight( Gfx.FONT_NUMBER_THAI_HOT ) / 2.0 );
		me.captionOffset = me.timeOffset - Gfx.getFontHeight( Gfx.FONT_TINY );
	}

	function onShow() {
	}

	function onUpdate( dc ) {
		var clockTime = System.getClockTime();
		var is24Hour = System.getDeviceSettings().is24Hour;
		if ( clockTime.hour != me.lastHour || is24Hour != me.lastIs24Hour ) {
			needsClear = true;
			me.lastHour = clockTime.hour;
			me.lastIs24Hour = is24Hour;
		}

		if ( needsClear ) {
			dc.setColor( Gfx.COLOR_BLACK, Gfx.COLOR_BLACK );
			dc.clear();
		}

		if ( isBreakTimerStarted ) {
			dc.setColor( Gfx.COLOR_GREEN, Gfx.COLOR_BLACK );
			if ( needsClear ) {
				dc.drawText( me.centerX, me.pomodoroOffset, Gfx.FONT_MEDIUM, isLongBreak() ? me.longBreakLabel : me.shortBreakLabel, Gfx.TEXT_JUSTIFY_CENTER );
			}
			me.drawMinutes( dc );

			dc.setColor( Gfx.COLOR_DK_GREEN, Gfx.COLOR_BLACK );
			me.drawCaption( dc );
		} else if ( isPomodoroTimerStarted ) {
			dc.setColor( Gfx.COLOR_YELLOW, Gfx.COLOR_BLACK );
			me.drawMinutes( dc );

			dc.setColor( Gfx.COLOR_ORANGE, Gfx.COLOR_BLACK );
			me.drawCaption( dc );
		} else {
			if ( needsClear ) {
				dc.setColor( Gfx.COLOR_ORANGE, Gfx.COLOR_BLACK );
				dc.drawText( me.centerX, me.readyLabelOffset, Gfx.FONT_LARGE, me.readyLabel, Gfx.TEXT_JUSTIFY_CENTER );
			}
		}

		if ( ! isBreakTimerStarted && needsClear ) {
			dc.setColor( Gfx.COLOR_LT_GRAY, Gfx.COLOR_BLACK );
			dc.drawText( me.centerX, me.pomodoroOffset, Gfx.FONT_MEDIUM, "Pomodoro #" + pomodoroNumber, Gfx.TEXT_JUSTIFY_CENTER );
		}

		dc.setColor( Gfx.COLOR_LT_GRAY, Gfx.COLOR_BLACK );
		dc.drawText( me.centerX, me.timeOffset, Gfx.FONT_NUMBER_MILD, me.formatTime( clockTime, is24Hour ), Gfx.TEXT_JUSTIFY_CENTER );

		needsClear = true;
	}

	hidden function drawMinutes( dc as Gfx.Dc ) as Void {
		dc.drawText( me.centerX, me.minutesOffset, Gfx.FONT_NUMBER_THAI_HOT, me.formatAsDoubleDigit( minutes ), Gfx.TEXT_JUSTIFY_CENTER );
	}

	hidden function drawCaption( dc as Gfx.Dc ) as Void {
		dc.drawText( me.centerX, me.captionOffset, Gfx.FONT_TINY, me.pomodoroSubtitle, Gfx.TEXT_JUSTIFY_CENTER );
	}

	function onHide() {
	}

	hidden function formatTime( clockTime as System.ClockTime, is24Hour as Boolean ) as String {
		var minute = ":" + me.formatAsDoubleDigit( clockTime.min );
		if ( is24Hour ) {
			return me.formatAsDoubleDigit( clockTime.hour ) + minute;
		}

		var hour = clockTime.hour % 12;
		return ( hour == 0 ? 12 : hour ).toString() + minute;
	}

	function formatAsDoubleDigit(number as Number) as String {
		if ( number >= 10 ) {
			return number.toString();
		}

		return "0" + number;
	}
}
