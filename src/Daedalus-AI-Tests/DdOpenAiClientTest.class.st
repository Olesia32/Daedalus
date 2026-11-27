Class {
	#name : 'DdOpenAiClientTest',
	#superclass : 'TestCase',
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'helpers' }
DdOpenAiClientTest >> conversation [
	^ OrderedCollection new
		  add: #user -> 'make a form';
		  add: #model -> '{}';
		  add: #user -> 'fix it';
		  yourself

]

{ #category : 'tests' }
DdOpenAiClientTest >> testBody [

	| client body messages |
	client := DdOpenAiClient new
		          setProvider: (DdLlmProvider named: #groq)
		          apiKey: 'k'
		          model: 'm'
		          baseUrl: 'http://x';
		          yourself.
	body := client requestBodyFor: self conversation system: 'be brief'.
	messages := body at: 'messages'.
	self
		assert: (messages collect: [ :each | each at: 'role' ]) asArray
		equals: #( 'system' 'user' 'assistant' 'user' ).
	self assert: ((body at: 'response_format') at: 'type') equals: 'json_object'.
	self assert: (body at: 'temperature') equals: 0.
	self assert: (client headers at: 'Authorization') equals: 'Bearer k'

]

{ #category : 'tests' }
DdOpenAiClientTest >> testCheckReadyWantsAKeyAndAModel [
	| client provider |
	provider := DdLlmProvider named: #openai.
	client := DdOpenAiClient new.
	client setProvider: provider apiKey: '' model: 'm' baseUrl: 'http://x'.
	self should: [ client checkReady ] raise: DdAiError.
	client setProvider: provider apiKey: 'k' model: '' baseUrl: 'http://x'.
	self should: [ client checkReady ] raise: DdAiError.
	client setProvider: provider apiKey: 'k' model: 'm' baseUrl: 'http://x'.
	self shouldnt: [ client checkReady ] raise: DdAiError

]

{ #category : 'tests' }
DdOpenAiClientTest >> testErrorMessage [
	self assert: ((DdOpenAiClient new
			  errorMessageFrom: '{"error":{"message":"Invalid API key","type":"x"}}'
			  status: 401) includesSubstring: 'Invalid API key')

]

{ #category : 'tests' }
DdOpenAiClientTest >> testTextFromJson [
	"Reply."

	self
		assert: (DdOpenAiClient new textFromJson: (STONJSON fromString:
					  '{"choices":[{"message":{"role":"assistant","content":"{\"a\":1}"}}]}'))
		equals: '{"a":1}'

]

{ #category : 'tests' }
DdOpenAiClientTest >> testWithoutJsonModeOrKey [

	| client body |
	client := DdOpenAiClient new
		          setProvider: (DdLlmProvider named: #custom)
		          apiKey: nil
		          model: 'm'
		          baseUrl: 'http://x';
		          yourself.
	body := client requestBodyFor: self conversation system: 's'.
	self deny: (body includesKey: 'response_format').
	self deny: (body includesKey: 'temperature').
	self assert: client headers isEmpty

]
