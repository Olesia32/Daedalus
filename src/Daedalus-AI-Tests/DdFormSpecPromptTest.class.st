Class {
	#name : 'DdFormSpecPromptTest',
	#superclass : 'TestCase',
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'tests' }
DdFormSpecPromptTest >> testAsksForTheWholeForm [

	| prompt |
	prompt := DdFormSpecPrompt systemInstruction.
	#( 'WHOLE form' 'Never rename' 'character for character' 'language of the request'
	   'titleLabel' 'Example of a change' ) do: [ :each |
		self assert: (prompt includesSubstring: each) description: each ]

]

{ #category : 'tests' }
DdFormSpecPromptTest >> testCopyablePromptFor [
	"Copyable prompt."

	| prompt |
	prompt := DdFormSpecPrompt copyablePromptFor: 'a login form'.
	self assert: (prompt includesSubstring: 'a login form').
	self assert: (prompt includesSubstring: 'JSON only')

]

{ #category : 'tests' }
DdFormSpecPromptTest >> testCopyablePromptForCurrent [
	"Copyable prompt with the current form."

	| prompt |
	prompt := DdFormSpecPrompt
		          copyablePromptFor: 'add a button'
		          current: (STONJSON fromString: self validAnswer).
	self assert: (prompt includesSubstring: 'The current form').
	self assert: (prompt includesSubstring: 'add a button')

]

{ #category : 'tests' }
DdFormSpecPromptTest >> testExampleAnswer [
	"Example is accepted."
	"The worked example must be something the designer itself accepts, or it teaches the model
	a mistake."

	DdFormSpecLayoutBuilder new sourceFor:
		(STONJSON fromString: DdFormSpecPrompt exampleCurrent).
	DdFormSpecLayoutBuilder new sourceFor:
		(STONJSON fromString: DdFormSpecPrompt exampleAnswer)

]

{ #category : 'tests' }
DdFormSpecPromptTest >> testRequestForCurrent [
	"Request for a new form is the text alone."
	self assert: (DdFormSpecPrompt requestFor: 'a login form' current: nil) equals: 'a login form'

]

{ #category : 'tests' }
DdFormSpecPromptTest >> testSystemInstruction [
	"Is read from the model."

	| prompt |
	prompt := DdFormSpecPrompt systemInstruction.
	#( 'box' 'paned' 'grid' 'absolute' 'scroll' 'overlay' 'frame' 'spacing' 'homogeneous'
	   'positionOfSlider' 'cell' 'span' 'extent' 'fontSize' 'radioGroup' '"version": 2' ) do: [
		:each | self assert: (prompt includesSubstring: each) description: each ]

]

{ #category : 'helpers' }
DdFormSpecPromptTest >> validAnswer [
	^ DdFormSpecLayoutBuilderTest new loginFormJson

]
