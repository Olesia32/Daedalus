Class {
	#name : 'DdAddWidgetServiceTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-Services',
	#package : 'Daedalus-Tests',
	#tag : 'Services'
}

{ #category : 'helpers' }
DdAddWidgetServiceTest >> descriptorLabelled: aString [
	^ DdWidgetRegistry all detect: [ :each | each label = aString ]

]

{ #category : 'helpers' }
DdAddWidgetServiceTest >> service [
	^ DdAddWidgetService new presenterClass: self presenterClass

]

{ #category : 'tests' }
DdAddWidgetServiceTest >> testAddInstVar [
	"Existing variable is not added twice."
	| before |
	before := self presenterClass instVarNames size.
	self service addInstVar: 'a'.
	self assert: self presenterClass instVarNames size equals: before

]

{ #category : 'tests' }
DdAddWidgetServiceTest >> testAddVariableFor [
	"Add variable leaves the layout alone."
	| before |
	before := (self presenterClass >> #defaultLayout) sourceCode.
	self assert: (self service addVariableFor: (self descriptorLabelled: 'Label')) equals: 'label1'.
	self assert: (self presenterClass >> #defaultLayout) sourceCode equals: before

]

{ #category : 'tests' }
DdAddWidgetServiceTest >> testAddWidget [
	"Add widget declares initialises and places it."
	| name |
	name := self service addWidget: (self descriptorLabelled: 'Button').
	self assert: name equals: 'button1'.
	self assert: (self presenterClass instVarNames includes: #button1).
	self assert: ((self presenterClass >> #initializePresenters) sourceCode
			 includesSubstring: 'button1 := PresenterDecorator wrap: SpButtonPresenter').
	self assert: self currentTreeLines last equals: '  button1 #add: #()'.
	self assertAdaptersBuilt: #( 'a' 'button1' ) in: self buildPresenter

]

{ #category : 'tests' }
DdAddWidgetServiceTest >> testNamesComeFromTheLabelAndNeverClash [
	| service descriptor |
	service := self service.
	descriptor := self descriptorLabelled: 'Text Input'.
	self assert: (service generateVarNameFor: descriptor) equals: 'textinput1'.
	service addInstVar: 'textinput1'.
	self assert: (service generateVarNameFor: descriptor) equals: 'textinput2'

]

{ #category : 'tests' }
DdAddWidgetServiceTest >> testPatchInitializePresentersInitExpression [
	"Initialize presenters is written when missing."
	| source |
	self presenterClass removeSelector: #initializePresenters.
	self service patchInitializePresenters: 'a' initExpression: 'self newButton'.
	source := (self presenterClass >> #initializePresenters) sourceCode.
	self assert: (source includesSubstring: 'super initializePresenters').
	self assert: (source includesSubstring: 'a := self newButton')

]
