Class {
	#name : 'DdLlmProviderTest',
	#superclass : 'TestCase',
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'tests' }
DdLlmProviderTest >> testClientClass [
	"Every provider names a client."
	DdLlmProvider all do: [ :each |
		self assert: (each clientClass inheritsFrom: DdLlmClient) description: each id ]

]

{ #category : 'tests' }
DdLlmProviderTest >> testNamed [
	"Named finds the provider."
	self assert: (DdLlmProvider named: 'anthropic') id equals: #anthropic.
	self assert: (DdLlmProvider named: #groq) equals: (DdLlmProvider named: #groq).
	self deny: (DdLlmProvider named: #groq) = (DdLlmProvider named: #openai)

]

{ #category : 'tests' }
DdLlmProviderTest >> testUnknownProviderFallsBackToTheFirst [

	self assert: (DdLlmProvider named: #nothing) id equals: #gemini

]
