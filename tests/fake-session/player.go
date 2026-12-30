package main

import (
	"fmt"
	"sync"

	"github.com/godbus/dbus/v5"
	"github.com/godbus/dbus/v5/prop"
)

// player is a music player without any music, as Plasma knows them.
type player struct {
	mu    sync.Mutex
	props *prop.Properties
}

const (
	playerPath = dbus.ObjectPath("/org/mpris/MediaPlayer2")
	playerName = "org.mpris.MediaPlayer2.fake"
	playerFace = "org.mpris.MediaPlayer2.Player"
)

func (p *player) PlayPause() *dbus.Error {
	p.mu.Lock()
	defer p.mu.Unlock()
	next := "Playing"
	if p.props.GetMust(playerFace, "PlaybackStatus") == "Playing" {
		next = "Paused"
	}
	p.props.SetMust(playerFace, "PlaybackStatus", next)
	fmt.Println("player", next)
	return nil
}
func (p *player) Pause() *dbus.Error { return p.PlayPause() }
func (p *player) Play() *dbus.Error  { return p.PlayPause() }
func (p *player) Next() *dbus.Error  { fmt.Println("player next"); return nil }
func (p *player) Previous() *dbus.Error {
	fmt.Println("player previous")
	return nil
}

func song(title, artist string) map[string]dbus.Variant {
	return map[string]dbus.Variant{
		"mpris:trackid": dbus.MakeVariant(dbus.ObjectPath("/song")),
		"mpris:length":  dbus.MakeVariant(int64(200_000_000)),
		"xesam:title":   dbus.MakeVariant(title),
		"xesam:artist":  dbus.MakeVariant([]string{artist}),
	}
}

// Song lets a player come that plays this; with an empty title it goes.
func (c control) Song(title, artist string) *dbus.Error {
	conn, p := c.v.conn, &c.v.player
	if title == "" {
		if _, err := conn.ReleaseName(playerName); err != nil {
			return dbus.MakeFailedError(err)
		}
		return nil
	}
	p.mu.Lock()
	defer p.mu.Unlock()
	if p.props != nil {
		p.props.SetMust(playerFace, "Metadata", song(title, artist))
	} else {
		fixed := func(v any) *prop.Prop { return &prop.Prop{Value: v, Emit: prop.EmitTrue} }
		props, err := prop.Export(conn, playerPath, prop.Map{
			"org.mpris.MediaPlayer2": {"Identity": fixed("Fake"), "CanQuit": fixed(false), "CanRaise": fixed(false), "HasTrackList": fixed(false),
				"SupportedUriSchemes": fixed([]string{}), "SupportedMimeTypes": fixed([]string{})},
			playerFace: {"PlaybackStatus": fixed("Playing"), "Metadata": fixed(song(title, artist)), "Rate": fixed(1.0), "MinimumRate": fixed(1.0), "MaximumRate": fixed(1.0),
				"Volume": fixed(1.0), "Position": fixed(int64(0)), "CanGoNext": fixed(true), "CanGoPrevious": fixed(true), "CanPlay": fixed(true), "CanPause": fixed(true),
				"CanSeek": fixed(false), "CanControl": fixed(true)},
		})
		if err != nil {
			return dbus.MakeFailedError(err)
		}
		p.props = props
		if err := conn.Export(p, playerPath, playerFace); err != nil {
			return dbus.MakeFailedError(err)
		}
	}
	if _, err := conn.RequestName(playerName, dbus.NameFlagDoNotQueue); err != nil {
		return dbus.MakeFailedError(err)
	}
	return nil
}
