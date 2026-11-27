Class {
	#name : 'DdLayoutCodeEditorPresenterTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'fixtures' }
DdLayoutCodeEditorPresenterTest >> initializeSource [
	^ 'initializePresenters
	titleLabel := self newLabel.
	titleLabel label: ''Hi''; yourself.
	emailInput := self newTextInput.
	emailInput placeholder: ''x''.
	other := 3.
	emailInput text: ''late'''

]

{ #category : 'fixtures' }
DdLayoutCodeEditorPresenterTest >> layoutSource [
	^ 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: (SpBoxLayout newLeftToRight add: emailLabel; yourself) expand: false;
		add: email height: 30;
		add: (SpPanedLayout newLeftToRight second: right; first: left; yourself);
		yourself'

]

{ #category : 'tests - methods' }
DdLayoutCodeEditorPresenterTest >> testAssignmentAndTheStatementsRightAfterIt [
	self assert: (self textOf: 'titleLabel') equals: 'titleLabel := self newLabel.
	titleLabel label: ''Hi''; yourself'.
	self assert: (self textOf: 'emailInput') equals: 'emailInput := self newTextInput.
	emailInput placeholder: ''x'''

]

{ #category : 'tests - methods' }
DdLayoutCodeEditorPresenterTest >> testRangeOfInitializationOfIn [
	"No such widget."
	self assert: (self textOf: 'nobody') isNil.
	self assert: (DdLayoutCodeEditorPresenter rangeOfInitializationOf: 'a' in: 'initializePresenters ^ (') isNil

]

{ #category : 'tests - highlighting' }
DdLayoutCodeEditorPresenterTest >> testRangeOfNodeAtIn [
	"Layouts are highlighted."
	self assert: (self textAt: #(  )) equals: 'SpBoxLayout newTopToBottom'.
	self
		assert: (self textAt: #( 1 ))
		equals: 'add: (SpBoxLayout newLeftToRight add: emailLabel; yourself) expand: false'

]

{ #category : 'tests - highlighting' }
DdLayoutCodeEditorPresenterTest >> testRangeOfWidgetNamedIn [
	"Widgets are found by exact name."
	| range |
	range := DdLayoutCodeEditorPresenter rangeOfWidgetNamed: 'email' in: self layoutSource.
	self assert: (self layoutSource copyFrom: range first to: range last) equals: 'add: email height: 30'.
	range := DdLayoutCodeEditorPresenter rangeOfWidgetNamed: 'emailLabel' in: self layoutSource.
	self assert: (self layoutSource copyFrom: range first to: range last) equals: 'add: emailLabel'

]

{ #category : 'tests - highlighting' }
DdLayoutCodeEditorPresenterTest >> testRewrittenPanedChildrenStillPointAtTheirCode [
	"The parser rewrites first:/second: as add:, in position order: left comes first."
	self assert: (self textAt: #( 3 1 )) equals: 'left'.
	self assert: (self textAt: #( 3 2 )) equals: 'right'

]

{ #category : 'tests - methods' }
DdLayoutCodeEditorPresenterTest >> testSwitchTo [
	"Editor switches between the two methods."
	| class editor |
	class := SpPresenter newAnonymousSubclass.
	class compile: 'defaultLayout
	^ SpBoxLayout newTopToBottom yourself; yourself'.
	class compile: 'initializePresenters
	super initializePresenters'.
	editor := DdLayoutCodeEditorPresenter new.
	editor classToEdit: class.
	self assert: (editor currentText asString beginsWith: 'defaultLayout').
	editor switchTo: #initializePresenters.
	self assert: editor editedSelector equals: #initializePresenters.
	self assert: (editor currentText asString beginsWith: 'initializePresenters').
	self deny: editor hasUnsavedChanges

]

{ #category : 'tests - methods' }
DdLayoutCodeEditorPresenterTest >> testTogglesFollowTheMethodShown [
	| class editor toggles |
	class := SpPresenter newAnonymousSubclass.
	class compile: 'defaultLayout
	^ SpBoxLayout newTopToBottom yourself; yourself'.
	class compile: 'initializePresenters
	super initializePresenters'.
	editor := DdLayoutCodeEditorPresenter new.
	editor classToEdit: class.
	editor methodList.
	toggles := editor instVarNamed: 'methodToggles'.
	self assert: (toggles collect: [ :each | each state ]) asArray equals: #( true false ).
	editor switchTo: #initializePresenters.
	self assert: (toggles collect: [ :each | each state ]) asArray equals: #( false true )

]

{ #category : 'tests - highlighting' }
DdLayoutCodeEditorPresenterTest >> testUnreadableCodeGivesNothing [
	self assert: (DdLayoutCodeEditorPresenter rangeOfNodeAt: #( 1 ) in: 'defaultLayout ^ ') isNil.
	self assert: (DdLayoutCodeEditorPresenter rangeOfWidgetNamed: 'nobody' in: self layoutSource) isNil

]

{ #category : 'private' }
DdLayoutCodeEditorPresenterTest >> textAt: aPath [
	| range |
	range := DdLayoutCodeEditorPresenter rangeOfNodeAt: aPath in: self layoutSource.
	^ range ifNotNil: [ self layoutSource copyFrom: range first to: range last ]

]

{ #category : 'private' }
DdLayoutCodeEditorPresenterTest >> textOf: aVarName [
	| range |
	range := DdLayoutCodeEditorPresenter rangeOfInitializationOf: aVarName in: self initializeSource.
	^ range ifNotNil: [ self initializeSource copyFrom: range first to: range last ]

]
