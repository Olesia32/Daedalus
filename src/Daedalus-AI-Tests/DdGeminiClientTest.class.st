Class {
	#name : 'DdGeminiClientTest',
	#superclass : 'TestCase',
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'tests' }
DdGeminiClientTest >> testErrorMessageFromStatus [
	"Error message."

	self assert: ((DdGeminiClient new
			  errorMessageFrom: '{"error":{"code":400,"message":"API key not valid"}}'
			  status: 400) includesSubstring: 'API key not valid')

]

{ #category : 'tests' }
DdGeminiClientTest >> testNoCandidates [

	self
		should: [ DdGeminiClient new textFromReply: '{"promptFeedback":{"blockReason":"OTHER"}}' ]
		raise: DdAiError

]

{ #category : 'tests' }
DdGeminiClientTest >> testRequestBodyForSystem [
	"Request body."

	| body |
	body := DdGeminiClient new
		        requestBodyFor: (OrderedCollection with: #user -> 'hi')
		        system: 'be brief'.
	self assert: ((body at: 'contents') first at: 'role') equals: 'user'.
	self
		assert: ((body at: 'generationConfig') at: 'responseMimeType')
		equals: 'application/json'.
	self assert: ((STONJSON toString: body) includesSubstring: 'be brief')

]

{ #category : 'tests' }
DdGeminiClientTest >> testTextFromReply [

	self
		assert: (DdGeminiClient new textFromReply:
				 '{"candidates":[{"content":{"parts":[{"text":"{\"a\":1}"}]}}]}')
		equals: '{"a":1}'

]
