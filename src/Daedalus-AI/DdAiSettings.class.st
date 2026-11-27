"
I hold the AI settings of the image on my class side: the chosen provider, and for each provider its API key, model and
base URL. A key not typed in the settings is taken from the provider's environment variable. I also create the client
for the current provider.

### Hierarchy
`Object`
`DdAiSettings` (this is me)

### Class Variables
- _ProviderId_: `Symbol` — the id of the current `DdLlmProvider`
- _Keys_: `Dictionary` — provider id -> API key typed in the settings
- _Models_: `Dictionary` — provider id -> model name
- _BaseUrls_: `Dictionary` — provider id -> base URL

### Public API
- `DdAiSettings class>>#provider` — the current provider
- `DdAiSettings class>>#newClient` — a ready `DdLlmClient` for the current provider
- `DdAiSettings class>>#summary` — e.g. 'Gemini - gemini-3.5-flash-lite'
- `DdAiSettings class>>#forgetKeys` — removes every stored key, before giving the image to someone else
"
Class {
	#name : 'DdAiSettings',
	#superclass : 'Object',
	#classVars : [
		'BaseUrls',
		'Keys',
		'Models',
		'ProviderId'
	],
	#category : 'Daedalus-AI',
	#package : 'Daedalus-AI'
}

{ #category : 'current provider' }
DdAiSettings class >> apiKey [

	^ self keyFor: self provider
]

{ #category : 'current provider' }
DdAiSettings class >> apiKey: aString [

	self key: aString for: self provider
]

{ #category : 'per provider' }
DdAiSettings class >> baseUrl: aString for: aProvider [

	self baseUrls at: aProvider id put: aString
]

{ #category : 'per provider' }
DdAiSettings class >> baseUrlFor: aProvider [

	| url |
	url := self baseUrls at: aProvider id ifAbsent: [ '' ].
	^ url isEmpty
		  ifTrue: [ aProvider baseUrl ]
		  ifFalse: [ url ]
]

{ #category : 'per provider' }
DdAiSettings class >> baseUrls [
	^ BaseUrls ifNil: [ BaseUrls := Dictionary new ]
]

{ #category : 'state' }
DdAiSettings class >> forgetKeys [
	"Before giving the image to someone else."

	Keys := nil
]

{ #category : 'per provider' }
DdAiSettings class >> key: aString for: aProvider [
	self keys at: aProvider id put: aString
]

{ #category : 'per provider' }
DdAiSettings class >> keyFor: aProvider [
	"Typed in the settings, otherwise the provider's environment variable; nil when neither."

	| key |
	key := self storedKeyFor: aProvider.
	key isEmpty ifFalse: [ ^ key ].
	aProvider keyVariable ifNil: [ ^ nil ].
	^ OSEnvironment current at: aProvider keyVariable ifAbsent: [ nil ]
]

{ #category : 'per provider' }
DdAiSettings class >> keys [
	^ Keys ifNil: [ Keys := Dictionary new ]
]

{ #category : 'current provider' }
DdAiSettings class >> model [
	^ self modelFor: self provider
]

{ #category : 'current provider' }
DdAiSettings class >> model: aString [
	self model: aString for: self provider
]

{ #category : 'per provider' }
DdAiSettings class >> model: aString for: aProvider [
	self models at: aProvider id put: aString
]

{ #category : 'per provider' }
DdAiSettings class >> modelFor: aProvider [

	| model |
	model := self models at: aProvider id ifAbsent: [ '' ].
	^ model isEmpty
		  ifTrue: [ aProvider defaultModel ]
		  ifFalse: [ model ]
]

{ #category : 'per provider' }
DdAiSettings class >> models [
	^ Models ifNil: [ Models := Dictionary new ]
]

{ #category : 'clients' }
DdAiSettings class >> newClient [
	^ self newClientFor: self provider
]

{ #category : 'clients' }
DdAiSettings class >> newClientFor: aProvider [

	^ aProvider clientClass new
		  setProvider: aProvider
		  apiKey: (self keyFor: aProvider)
		  model: (self modelFor: aProvider)
		  baseUrl: (self baseUrlFor: aProvider);
		  yourself
]

{ #category : 'provider' }
DdAiSettings class >> provider [
	^ DdLlmProvider named: self providerId
]

{ #category : 'provider' }
DdAiSettings class >> providerId [
	^ ProviderId ifNil: [ #gemini ]
]

{ #category : 'provider' }
DdAiSettings class >> providerId: aSymbol [
	ProviderId := aSymbol asSymbol
]

{ #category : 'state' }
DdAiSettings class >> state [
	^ {
		  ProviderId.
		  Keys.
		  Models.
		  BaseUrls }
]

{ #category : 'state' }
DdAiSettings class >> state: anArray [

	ProviderId := anArray first.
	Keys := anArray second.
	Models := anArray third.
	BaseUrls := anArray fourth
]

{ #category : 'per provider' }
DdAiSettings class >> storedKeyFor: aProvider [
	"Only what was typed in the settings."

	^ self keys at: aProvider id ifAbsent: [ '' ]
]

{ #category : 'current provider' }
DdAiSettings class >> summary [
	"Gemini - gemini-3.5-flash-lite"

	| model |
	model := self model.
	^ self provider label , ' - ' , (model isEmpty
		   ifTrue: [ 'no model chosen' ]
		   ifFalse: [ model ])
]
