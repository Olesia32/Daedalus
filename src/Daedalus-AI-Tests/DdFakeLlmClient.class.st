"
A model that answers from a list, and remembers what it was asked.
"
Class {
	#name : 'DdFakeLlmClient',
	#superclass : 'DdLlmClient',
	#instVars : [
		'answers',
		'conversations'
	],
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'answering' }
DdFakeLlmClient >> answerTo: aConversation system: aSystemText [
	conversations add: aConversation copy.
	^ answers removeFirst

]

{ #category : 'accessing' }
DdFakeLlmClient >> answers: aCollection [
	answers := aCollection asOrderedCollection.
	conversations := OrderedCollection new

]

{ #category : 'accessing' }
DdFakeLlmClient >> conversations [
	"What it was asked, one copy per call (the generator keeps adding to the same one)."

	^ conversations

]
