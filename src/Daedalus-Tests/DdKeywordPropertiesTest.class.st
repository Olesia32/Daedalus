Class {
	#name : 'DdKeywordPropertiesTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-Services',
	#package : 'Daedalus-Tests',
	#tag : 'Services'
}

{ #category : 'helpers' }
DdKeywordPropertiesTest >> patch: aSource selector: aSelector value: aValue [
	| ast |
	ast := OCParser parseMethod: aSource.
	(DdKeywordProperties new
		 varName: 'ok';
		 selector: aSelector;
		 value: aValue;
		 yourself) patchSource: ast.
	^ ast formattedCode

]

{ #category : 'tests' }
DdKeywordPropertiesTest >> testApplyTo [
	"Applies itself to a live presenter."
	| button |
	button := SpButtonPresenter new.
	(DdKeywordProperties new varName: 'ok'; selector: 'label:'; value: 'Go'; yourself) applyTo: button.
	self assert: button label equals: 'Go'

]

{ #category : 'tests' }
DdKeywordPropertiesTest >> testInsertsANewMessageRightAfterTheAssignment [
	| code |
	code := self patch: 'initializePresenters
	ok := self newButton.
	other := self newLabel' selector: 'fontSize:' value: 14.
	self assert: (code indexOfSubCollection: 'ok fontSize: 14') > (code indexOfSubCollection: 'ok := self newButton').
	self assert: (code indexOfSubCollection: 'ok fontSize: 14') < (code indexOfSubCollection: 'other :=')

]

{ #category : 'tests' }
DdKeywordPropertiesTest >> testPatchSource [
	"Finds the message in a cascade."
	| code |
	code := self patch: 'initializePresenters
	ok := self newButton.
	ok label: ''Old''; yourself' selector: 'label:' value: 'New'.
	self assert: (code includesSubstring: '''New''').
	self deny: (code includesSubstring: 'Old')

]

{ #category : 'tests' }
DdKeywordPropertiesTest >> testReplacesTheValueOfAnExistingMessage [
	| code |
	code := self patch: 'initializePresenters
	ok := self newButton.
	ok label: ''Old''' selector: 'label:' value: 'New'.
	self assert: (code includesSubstring: 'ok label: ''New''').
	self deny: (code includesSubstring: 'Old')

]

{ #category : 'tests' }
DdKeywordPropertiesTest >> testUnknownVariableChangesNothing [
	| source |
	source := 'initializePresenters
	other := self newLabel'.
	self
		assert: (self patch: source selector: 'label:' value: 'x')
		equals: (OCParser parseMethod: source) formattedCode

]
