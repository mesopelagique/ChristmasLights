# ChristmasLights

**A string of Christmas lights around a text input, for 4D forms.** Built on [Hero](https://github.com/mesopelagique/Hero) (`cs.hero`).

<p align="center"><img src="Documentation/christmaslights.gif" width="600" alt="The ChristmasLights demo — twinkle, chase, blink and rainbow modes" /></p>

## Run it

Open the project — `On Startup` opens the demo, already twinkling. Try **Chase**, **Blink**, **Rainbow** and **Off**.

## Nothing moves, only colours do

A bulb is two ovals: the glass, and a dimmer halo behind it. 4D form objects have no opacity, so a halo that goes out is simply tweened to the colour of the stage. The rainbow is interpolated in `hsv`, to keep the in-between tones vivid.

The 48 bulbs share one metronome, itself a tween on a hidden object, so they can not drift apart:

```4d
This.transition.animate("metronome").duration($ms).then(Formula(Form.lights._beat())).start()
```

## `cs.ChristmasLights`

```4d
Form.lights:=cs.ChristmasLights.new(Form.transition)
Form.lights.play("twinkle")
```

| Member | |
|:-|:-|
| `.play($mode)` | `"twinkle"`, `"chase"`, `"blink"`, `"rainbow"` or `"off"`. |
| `.colours` | The palette, one colour per bulb in turn. |

The instance must be stored in `Form.lights`. The form provides a `stage` rectangle, a hidden `metronome` object, and the bulbs `bulb_1…n` with their `halo_1…n`, wherever you want them: around an input, a logo, a whole window.
