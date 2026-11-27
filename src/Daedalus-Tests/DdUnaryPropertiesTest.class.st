Class {
	#name : 'DdUnaryPropertiesTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-Services',
	#package : 'Daedalus-Tests',
	#tag : 'Services'
}

{ #category : 'helpers' }
DdUnaryPropertiesTest >> patch: aSource state: aBoolean [
	| ast |
	ast := OCParser parseMethod: aSource.
	(DdUnaryProperties new
		 varName: 'title';
		 selector: 'bold';
		 oppositeSelector: 'notBold';
		 state: aBoolean;
		 yourself) patchSource: ast.
	^ ast formattedCode

]

{ #category : 'tests' }
DdUnaryPropertiesTest >> testOnAddsTheMessageAfterTheAssignment [
	| code |
	code := self patch: 'initializePresenters
	title := self newLabel.
	other := 1' state: true.
	self assert: (code includesSubstring: 'title bold').
	self assert: (code indexOfSubCollection: 'title bold') < (code indexOfSubCollection: 'other :=')

]

{ #category : 'tests' }
DdUnaryPropertiesTest >> testOnDoesNotRepeatTheMessage [
	| code |
	code := self patch: 'initializePresenters
	title := self newLabel.
	title bold' state: true.
	self assert: (code allRangesOfSubstring: 'title bold') size equals: 1

]

{ #category : 'tests' }
DdUnaryPropertiesTest >> testPatchSource [
	"Off removes the message and its opposite."
	| code |
	code := self patch: 'initializePresenters
	title := self newLabel.
	title bold.
	title notBold' state: false.
	self deny: (code includesSubstring: 'title bold').
	self deny: (code includesSubstring: 'notBold').
	self assert: (code includesSubstring: 'title := self newLabel')

]
