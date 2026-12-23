// ChristmasLights — animated by cs.hero

Case of

		//______________________________________________________
	: (Form event code=On Load)

		Form.transition:=cs.hero.ElementTransition.new()
		Form.message:=""
		Form.lights:=cs.ChristmasLights.new(Form.transition)
		Form.lights.play("twinkle")

		GOTO OBJECT(*; "message")

		//______________________________________________________
	: (Form event code=On Timer)

		Form.transition.onTimer()

		//______________________________________________________
	: (Form event code=On Clicked)

		// btn_twinkle, btn_chase…
		If (FORM Event.objectName="btn_@")

			Form.lights.play(Substring(FORM Event.objectName; 5))

		End if

		//______________________________________________________
	: (Form event code=On Unload)

		SET TIMER(0)

		//______________________________________________________
End case
