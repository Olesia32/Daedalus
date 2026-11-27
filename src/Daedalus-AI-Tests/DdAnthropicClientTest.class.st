Class {
	#name : 'DdAnthropicClientTest',
	#superclass : 'TestCase',
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'helpers' }
DdAnthropicClientTest >> conversation [
	^ OrderedCollection new
		  add: #user -> 'make a form';
		  add: #model -> '{}';
		  add: #user -> 'fix it';
		  yourself

]

{ #category : 'tests' }
DdAnthropicClientTest >> testBodyAndReply [

	| client body |
	client := DdAnthropicClient new
		          setProvider: (DdLlmProvider named: #anthropic)
		          apiKey: 'k'
		          model: 'm'
		          baseUrl: 'http://x';
		          yourself.
	body := client requestBodyFor: self conversation system: 'be brief'.
	self assert: (body at: 'system') equals: 'be brief'.
	self
		assert: ((body at: 'messages') collect: [ :each | each at: 'role' ]) asArray
		equals: #( 'user' 'assistant' 'user' ).
	self assert: (client headers at: 'x-api-key') equals: 'k'.
	self
		assert: (client textFromJson: (STONJSON fromString:
					  '{"content":[{"type":"text","text":"{\"a\":"},{"type":"text","text":"1}"}]}'))
		equals: '{"a":1}'

]

{ #category : 'tests' }
DdAnthropicClientTest >> testErrorMessage [
	self assert: ((DdAnthropicClient new
			  errorMessageFrom: '{"type":"error","error":{"type":"x","message":"overloaded"}}'
			  status: 529) includesSubstring: 'overloaded')

]
