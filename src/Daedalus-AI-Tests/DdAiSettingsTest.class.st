Class {
	#name : 'DdAiSettingsTest',
	#superclass : 'TestCase',
	#instVars : [
		'savedSettings'
	],
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'running' }
DdAiSettingsTest >> setUp [

	super setUp.
	savedSettings := DdAiSettings state.
	DdAiSettings state: {
			nil.
			nil.
			nil.
			nil }

]

{ #category : 'running' }
DdAiSettingsTest >> tearDown [

	DdAiSettings state: savedSettings.
	super tearDown

]

{ #category : 'tests' }
DdAiSettingsTest >> testEachProviderKeepsItsOwnSettings [

	| gemini groq |
	gemini := DdLlmProvider named: #gemini.
	groq := DdLlmProvider named: #groq.
	DdAiSettings key: 'g-key' for: gemini.
	DdAiSettings model: 'my-llama' for: groq.
	self assert: (DdAiSettings storedKeyFor: gemini) equals: 'g-key'.
	self assert: (DdAiSettings storedKeyFor: groq) equals: ''.
	self assert: (DdAiSettings modelFor: groq) equals: 'my-llama'.
	self assert: (DdAiSettings modelFor: gemini) equals: gemini defaultModel

]

{ #category : 'tests' }
DdAiSettingsTest >> testModelFor [
	"Ollama needs no key but a model."

	| client |
	client := DdAiSettings newClientFor: (DdLlmProvider named: #ollama).
	self should: [ client checkReady ] raise: DdAiError.
	DdAiSettings model: 'llama3.2' for: (DdLlmProvider named: #ollama).
	client := DdAiSettings newClientFor: (DdLlmProvider named: #ollama).
	self shouldnt: [ client checkReady ] raise: DdAiError

]

{ #category : 'tests' }
DdAiSettingsTest >> testNewClient [
	"New client follows the provider."

	DdAiSettings providerId: #anthropic.
	self assert: DdAiSettings newClient class equals: DdAnthropicClient.
	DdAiSettings providerId: #ollama.
	self assert: DdAiSettings newClient class equals: DdOpenAiClient.
	DdAiSettings providerId: #gemini.
	self assert: DdAiSettings newClient class equals: DdGeminiClient

]
