Class {
	#name : 'DdAiSettingsPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'savedSettings'
	],
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'running' }
DdAiSettingsPresenterTest >> setUp [
	super setUp.
	savedSettings := DdAiSettings state.
	DdAiSettings state: { nil. nil. nil. nil }

]

{ #category : 'running' }
DdAiSettingsPresenterTest >> tearDown [
	DdAiSettings state: savedSettings.
	super tearDown

]

{ #category : 'tests' }
DdAiSettingsPresenterTest >> testProvider [
	self assert: DdAiSettingsPresenter new provider equals: DdAiSettings provider

]

{ #category : 'tests' }
DdAiSettingsPresenterTest >> testShowProvider [
	| settings ollama |
	ollama := DdLlmProvider named: #ollama.
	settings := DdAiSettingsPresenter new.
	settings showProvider: ollama.
	self assert: (settings instVarNamed: 'baseUrlInput') text asString equals: ollama baseUrl.
	self assert: ((settings instVarNamed: 'keyHint') label includesSubstring: 'No key needed')

]

{ #category : 'tests' }
DdAiSettingsPresenterTest >> testTypedModelIsStored [
	"There is no Save button: what is typed is kept at once."
	| settings |
	settings := DdAiSettingsPresenter new.
	(settings instVarNamed: 'modelInput') text: 'my-model'.
	self assert: (DdAiSettings modelFor: settings provider) equals: 'my-model'

]
