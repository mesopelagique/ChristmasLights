/*
ChristmasLights — a string of lights around a form object, driven by Hero (cs.hero).

Nothing moves: every effect is colour being interpolated. A bulb is two ovals, the glass
(bulb_n) and a dimmer halo behind it (halo_n) that melts into the stage when off, since
4D form objects have no opacity.

One metronome — itself a tween, on a hidden object — beats for the whole string, so the
bulbs can not drift apart as separately chained loops would.

Store the instance in Form.lights, the callback reads it from there.
*/

property transition : cs.hero.ElementTransition
property mode : Text:="off"
property modes : Collection:=["twinkle"; "chase"; "blink"; "rainbow"; "off"]
property colours : Collection:=[0x00FF4B4B; 0x00FFC53D; 0x0046D37B; 0x004DA3FF; 0x00F277C6]
property bulbCount : Integer

property _night : Integer  // the colour lights fade to
property _shown : Collection:=[]  // what each bulb displays: a colour, or -1 when off
property _step : Integer:=0
property _beating : Boolean:=False

Class constructor($transition : cs.hero.ElementTransition)

	This.transition:=$transition
	This._night:=cs.hero.ElementState.new("stage").backgroundColor
	This.bulbCount:=0

	While (OBJECT Get type(*; "bulb_"+String(This.bulbCount+1))#Object type unknown)

		This.bulbCount:=This.bulbCount+1
		This._shown.push(-2)

	End while

	var $k : Integer

	For ($k; 0; This.bulbCount-1)

		This._light($k; -1; 1)

	End for

	// MARK:- [Public]
	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// "twinkle", "chase", "blink", "rainbow" or "off"
Function play($mode : Text)

	This.mode:=$mode
	This._step:=0

	If (Not(This._beating))

		This._beating:=True
		This._beat()

	End if

	// MARK:- [Engine]
	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// One beat: decide what every bulb shows, then wait for the next one
Function _beat()

	var $k; $ms : Integer
	var $count : Integer:=This.colours.length

	Case of

			//______________________________________________________
		: (This.mode="twinkle")  // A few bulbs change their mind

			$ms:=160

			For ($k; 0; This.bulbCount-1)

				If ((This._step=0) || ((Random%9)=0))

					This._light($k; ((Random%3)=0) ? -1 : This.colours[$k%$count]; 420)

				End if

			End for

			//______________________________________________________
		: (This.mode="chase")  // Groups of three running along the wire

			$ms:=170

			For ($k; 0; This.bulbCount-1)

				This._light($k; ((($k+This.bulbCount-(This._step%This.bulbCount))%6)<3) ? This.colours[$k%$count] : -1; 150)

			End for

			//______________________________________________________
		: (This.mode="blink")  // One in two

			$ms:=750

			For ($k; 0; This.bulbCount-1)

				This._light($k; ((($k+This._step)%2)=0) ? This.colours[$k%$count] : -1; 300)

			End for

			//______________________________________________________
		: (This.mode="rainbow")  // All on, the colours travel

			$ms:=650

			For ($k; 0; This.bulbCount-1)

				This._light($k; This.colours[($k+This._step)%$count]; 600)

			End for

			//______________________________________________________
		Else

			For ($k; 0; This.bulbCount-1)

				This._light($k; -1; 500)

			End for

			This._beating:=False

			return

			//______________________________________________________
	End case

	This._step:=This._step+1

	This.transition.animate("metronome").duration($ms).then(Formula(Form.lights._beat())).start()

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// Tween a bulb (0-based) and its halo to a colour, -1 to switch it off
Function _light($k : Integer; $colour : Integer; $ms : Integer)

	If (This._shown[$k]=$colour)

		return

	End if

	This._shown[$k]:=$colour

	// An unlit bulb keeps a hint of its own colour
	var $glass : Integer:=($colour<0) ? This._mix(This._night; This.colours[$k%This.colours.length]; 0.28) : $colour
	var $halo : Integer:=($colour<0) ? This._night : This._mix(This._night; $colour; 0.3)

	// From one hue to another, rgb would go through muddy tones
	var $space : Text:=(This.mode="rainbow") ? "hsv" : "rgb"

	var $bulb:=This.transition.animate("bulb_"+String($k+1)).to({foregroundColor: $glass; backgroundColor: $glass}).duration($ms).easing("easeOutQuad")
	$bulb.colorMode:=$space
	$bulb.start()
	var $haloTween:=This.transition.animate("halo_"+String($k+1)).to({foregroundColor: $halo; backgroundColor: $halo}).duration($ms).easing("easeOutQuad")
	$haloTween.colorMode:=$space
	$haloTween.start()

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
Function _mix($from : Integer; $to : Integer; $t : Real) : Integer

	var $red; $green; $blue : Integer
	$red:=Round((($from\65536)%256)+(((($to\65536)%256)-(($from\65536)%256))*$t); 0)
	$green:=Round((($from\256)%256)+(((($to\256)%256)-(($from\256)%256))*$t); 0)
	$blue:=Round(($from%256)+((($to%256)-($from%256))*$t); 0)

	return ($red*65536)+($green*256)+$blue
