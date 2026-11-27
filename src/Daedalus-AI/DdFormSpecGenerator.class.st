"
I ask a language model for a form description. I send the system instruction of `DdFormSpecPrompt` with the user's
request (and the current form, when it is being changed), cut the JSON out of the answer and check it against the target
class. When the answer has problems I send them back once and ask for a corrected one.

### Hierarchy
`Object`
`DdFormSpecGenerator` (this is me)

### Instance Variables
- _client_: `DdLlmClient` — the model to ask
- _attempts_: `Integer` — how many answers the last request took
- _targetClass_: `Class` — the class the answer will be imported into

### Public API
- `DdFormSpecGenerator>>#descriptionFor:current:` — a checked form description for a request
"
Class {
	#name : 'DdFormSpecGenerator',
	#superclass : 'Object',
	#instVars : [
		'client',
		'attempts',
		'targetClass'
	],
	#category : 'Daedalus-AI',
	#package : 'Daedalus-AI'
}

{ #category : 'answers' }
DdFormSpecGenerator class >> jsonPartOf: aString [
	"Models like to wrap the JSON in code fences or a sentence: keep from the first opening brace
	to the last closing one."

	| first last |
	first := aString indexOf: ${.
	last := aString lastIndexOf: $}.
	(first = 0 or: [ last < first ]) ifTrue: [ ^ aString ].
	^ aString copyFrom: first to: last
]

{ #category : 'constants' }
DdFormSpecGenerator class >> maxAttempts [
	"The first answer and one repair. More rarely helps and costs free-tier requests."

	^ 2
]

{ #category : 'accessing' }
DdFormSpecGenerator >> attempts [
"How many answers the last descriptionFor: took (1 = right the first time)."

	^ attempts
]

{ #category : 'accessing' }
DdFormSpecGenerator >> client: aClient [

	client := aClient
]

{ #category : 'generating' }
DdFormSpecGenerator >> descriptionFor: aRequest [
	^ self descriptionFor: aRequest current: nil
]

{ #category : 'generating' }
DdFormSpecGenerator >> descriptionFor: aRequest current: aDescriptionOrNil [
	"A form description (a Dictionary) DdFormSpecImporter can take. With aDescriptionOrNil the
	model changes that form instead of making a new one. An answer with problems goes back to the
	model with the list of problems, in the same conversation; when the last attempt still has
	some, DdFormSpecError lists them."

	| conversation answer problems |
	conversation := OrderedCollection with:
		                #user -> (DdFormSpecPrompt requestFor: aRequest current: aDescriptionOrNil).
	attempts := 0.
	[
	attempts := attempts + 1.
	answer := client answerTo: conversation system: DdFormSpecPrompt systemInstruction.
	problems := self problemsIn: answer.
	problems isEmpty ifTrue: [
		^ STONJSON fromString: (self class jsonPartOf: answer) ].
	attempts < self class maxAttempts ] whileTrue: [
		conversation
			add: #model -> answer;
			add: #user -> (self repairRequestFor: problems) ].
	^ DdFormSpecError signalProblems: problems
]

{ #category : 'private' }
DdFormSpecGenerator >> problemsIn: anAnswer [

	| description builder |
	description := [ STONJSON fromString: (self class jsonPartOf: anAnswer) ]
		               on: Error
		               do: [ ^ #( 'the answer is not valid JSON' ) ].
	builder := targetClass
		           ifNil: [ DdFormSpecLayoutBuilder new ]
		           ifNotNil: [ DdFormSpecImporter builderFor: targetClass ].
	[ builder sourceFor: description ]
		on: DdFormSpecError
		do: [ :error | ^ error problems ].
	^ #(  )

]

{ #category : 'private' }
DdFormSpecGenerator >> repairRequestFor: aCollection [

	^ 'Your description has these problems:' , String cr
	  , (String cr join: aCollection) , String cr
	  ,
	  'Fix them and answer with the whole corrected description, as JSON only.'
]

{ #category : 'accessing' }
DdFormSpecGenerator >> targetClass: aClass [
	"The class the answer will be imported into: its answers are checked against it."

	targetClass := aClass

]
