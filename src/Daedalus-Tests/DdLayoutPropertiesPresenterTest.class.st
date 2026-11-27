Class {
	#name : 'DdLayoutPropertiesPresenterTest',
	#superclass : 'DdTestCase',
	#instVars : [
		'tmpClass'
	],
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'running' }
DdLayoutPropertiesPresenterTest >> setUp [
	super setUp.
	tmpClass := Object newAnonymousSubclass.
	tmpClass compile: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		spacing: 4;
		add: (SpGridLayout new beRowNotHomogeneous; yourself);
		yourself'

]

{ #category : 'tests' }
DdLayoutPropertiesPresenterTest >> testApply [
	"Apply writes the code."
	| panel applied |
	panel := DdLayoutPropertiesPresenter forClass: tmpClass path: #(  ).
	panel whenAppliedDo: [ :editor | applied := editor ].
	(panel inputFor: #spacing:) text: '10'.
	(panel inputFor: #borderWidth:) text: '3'.
	panel apply.
	self assert: applied notNil.
	self assert: ((tmpClass >> #defaultLayout) sourceCode includesSubstring: 'spacing: 10').
	self assert: ((tmpClass >> #defaultLayout) sourceCode includesSubstring: 'borderWidth: 3')

]

{ #category : 'tests' }
DdLayoutPropertiesPresenterTest >> testApplyWritesConstraintsAndPropertiesTogether [
	| panel source |
	panel := DdLayoutPropertiesPresenter embeddedForClass: tmpClass path: #( 1 ).
	(panel constraintInputFor: #height) text: '120'.
	(panel inputFor: #rowSpacing:) text: '7'.
	panel apply.
	source := (tmpClass >> #defaultLayout) sourceCode.
	self assert: (source includesSubstring: 'height: 120').
	self assert: (source includesSubstring: 'rowSpacing: 7')

]

{ #category : 'tests' }
DdLayoutPropertiesPresenterTest >> testCheckingExpandClearsTheSize [
	| panel |
	tmpClass compile: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: (SpGridLayout new beRowNotHomogeneous; yourself) height: 105;
		yourself'.
	panel := DdLayoutPropertiesPresenter forClass: tmpClass path: #( 1 ).
	self deny: (panel constraintInputFor: #expand) state.
	self assert: (panel constraintInputFor: #height) text asString equals: '105'.
	(panel constraintInputFor: #expand) state: true.
	self assert: (panel constraintInputFor: #height) text asString equals: ''.
	panel apply.
	self deny: ((tmpClass >> #defaultLayout) sourceCode includesSubstring: 'height:')

]

{ #category : 'tests' }
DdLayoutPropertiesPresenterTest >> testConstraintInputFor [
	"Root has no parent section."
	| panel |
	panel := DdLayoutPropertiesPresenter forClass: tmpClass path: #(  ).
	self should: [ panel constraintInputFor: #expand ] raise: Error

]

{ #category : 'tests' }
DdLayoutPropertiesPresenterTest >> testFlagsOfANestedGrid [
	| panel |
	panel := DdLayoutPropertiesPresenter forClass: tmpClass path: #( 1 ).
	self assert: (panel inputFor: #beColumnHomogeneous) state.
	self deny: (panel inputFor: #beRowHomogeneous) state.
	(panel inputFor: #beRowHomogeneous) state: true.
	panel apply.
	self deny: ((tmpClass >> #defaultLayout) sourceCode includesSubstring: 'beRowNotHomogeneous')

]

{ #category : 'tests' }
DdLayoutPropertiesPresenterTest >> testInputFor [
	"Inputs show the current values."
	| panel |
	panel := DdLayoutPropertiesPresenter forClass: tmpClass path: #(  ).
	self assert: (panel inputFor: #spacing:) text asString equals: '4'.
	self assert: (panel inputFor: #borderWidth:) text asString equals: ''.
	self deny: (panel inputFor: #beHomogeneous) state

]

{ #category : 'tests' }
DdLayoutPropertiesPresenterTest >> testNestedGridShowsHowItSitsInTheBox [
	| panel |
	panel := DdLayoutPropertiesPresenter forClass: tmpClass path: #( 1 ).
	self assert: (panel constraintInputFor: #expand) state.
	self assert: (panel constraintInputFor: #height) text asString equals: ''

]

{ #category : 'tests' }
DdLayoutPropertiesPresenterTest >> testTypingASizeUnchecksExpand [
	| panel |
	panel := DdLayoutPropertiesPresenter forClass: tmpClass path: #( 1 ).
	self assert: (panel constraintInputFor: #expand) state.
	(panel constraintInputFor: #height) text: '80'.
	self deny: (panel constraintInputFor: #expand) state

]

{ #category : 'tests' }
DdLayoutPropertiesPresenterTest >> testTypingExpandingColumnsUnchecksSameWidth [
	| gridClass panel |
	gridClass := Object newAnonymousSubclass.
	gridClass compile: 'defaultLayout
	^ SpGridLayout new
		borderWidth: 0;
		yourself'.
	panel := DdLayoutPropertiesPresenter forClass: gridClass path: #(  ).
	self assert: (panel inputFor: #beColumnHomogeneous) state.
	(panel inputFor: #column:expand:) text: '2'.
	self deny: (panel inputFor: #beColumnHomogeneous) state.
	panel apply.
	self assert: ((gridClass >> #defaultLayout) sourceCode includesSubstring: 'column: 2 expand: true').
	self assert: ((gridClass >> #defaultLayout) sourceCode includesSubstring: 'beColumnNotHomogeneous')

]
