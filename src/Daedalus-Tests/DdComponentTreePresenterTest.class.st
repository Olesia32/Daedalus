Class {
	#name : 'DdComponentTreePresenterTest',
	#superclass : 'DdTestCase',
	#instVars : [
		'notifications'
	],
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'helpers' }
DdComponentTreePresenterTest >> assertNoNotifications [
	self
		assert: notifications isEmpty
		description: notifications printString

]

{ #category : 'helpers' }
DdComponentTreePresenterTest >> openTree [
	^ (DdComponentTreePresenter onClass: self presenterClass)
		  notifier: [ :text | notifications add: text ];
		  yourself

]

{ #category : 'running' }
DdComponentTreePresenterTest >> setUp [
	super setUp.
	notifications := OrderedCollection new

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testAddContainerViaTreeSelectsIt [

	| presenter |
	presenter := self openTree.
	presenter selectNodeAtPath: #( 3 ).
	presenter selectContainerKind: #verticalBox.
	presenter addContainerToSelection.
	self assertNoNotifications.
	self assert: presenter selectedNode path equals: #( 3 3 ).
	self
		assert: presenter selectedNode treeLabel
		equals: 'Vertical box (spacing: 4) [expand: false]'.
	self
		assert: self currentTreeLines last
		equals: '    Box #newTopToBottom spacing:'

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testButtonStates [
	| presenter |
	presenter := self openTree.
	presenter selectNodeAtPath: #(  ).
	self deny: presenter upButton isEnabled.
	self deny: presenter downButton isEnabled.
	self deny: presenter deleteButton isEnabled.
	presenter selectNodeAtPath: #( 1 ).
	self deny: presenter upButton isEnabled.
	self assert: presenter downButton isEnabled.
	self assert: presenter deleteButton isEnabled.
	presenter selectNodeAtPath: #( 3 ).
	self assert: presenter upButton isEnabled.
	self deny: presenter downButton isEnabled.
	self assert: presenter deleteButton isEnabled

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testDeleteSelection [
	"Delete selected widget."
	| presenter |
	presenter := self openTree.
	presenter selectNodeAtPath: #( 2 ).
	presenter deleteSelection.
	self assertNoNotifications.
	self
		assert: self currentTreeLines
		equals:
			{ 'Box #newTopToBottom spacing:'. '  a #add:expand: #(''false'')'.
			'  Box #newLeftToRight'. '    c #add:width: #(''50'')'.
			'    d #add: #()' }.
	self assert: presenter treePresenter roots size equals: 1

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testInvalidMoveIsReportedAndChangesNothing [
	| presenter before |
	presenter := self openTree.
	before := self currentTreeLines.
	presenter moveNodeAt: #( 3 ) into: #( 3 ) at: 1.
	self assert: notifications size equals: 1.
	self assert: self currentTreeLines equals: before

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testLayoutChangedHookFires [
	| presenter fired |
	fired := 0.
	presenter := self openTree.
	presenter whenLayoutChangedDo: [ fired := fired + 1 ].
	presenter selectNodeAtPath: #( 1 ).
	presenter moveSelectionDown.
	self assertNoNotifications.
	self assert: fired equals: 1

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testMoveDownKeepsSelection [
	| presenter |
	presenter := self openTree.
	presenter selectNodeAtPath: #( 1 ).
	presenter moveSelectionDown.
	self assertNoNotifications.
	self
		assert: presenter selectedNode treeLabel
		equals: 'a [expand: false]'.
	self assert: presenter selectedNode path equals: #( 2 ).
	self
		assert: self currentTreeLines
		equals:
			{ 'Box #newTopToBottom spacing:'. '  b #add: #()'. '  a #add:expand: #(''false'')'.
			'  Box #newLeftToRight'. '    c #add:width: #(''50'')'.
			'    d #add: #()' }

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testMoveNodeAtIntoAt [
	"Move node into container selects moved node."
	| presenter |
	presenter := self openTree.
	presenter moveNodeAt: #( 1 ) into: #( 3 ) at: 1.
	self assertNoNotifications.
	self
		assert: self currentTreeLines
		equals:
			{ 'Box #newTopToBottom spacing:'. '  b #add: #()'. '  Box #newLeftToRight'.
			'    a #add:expand: #(''false'')'. '    c #add:width: #(''50'')'.
			'    d #add: #()' }.
	self assert: presenter selectedNode path equals: #( 2 1 ).
	self
		assert: presenter selectedNode treeLabel
		equals: 'a [expand: false]'

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testMoveUpKeepsSelection [
	| presenter |
	presenter := self openTree.
	presenter selectNodeAtPath: #( 3 ).
	presenter moveSelectionUp.
	self assertNoNotifications.
	self
		assert: presenter selectedNode treeLabel
		equals: 'Horizontal box'.
	self assert: presenter selectedNode path equals: #( 2 ).
	self
		assert: self currentTreeLines
		equals:
			{ 'Box #newTopToBottom spacing:'. '  a #add:expand: #(''false'')'.
			'  Box #newLeftToRight'. '    c #add:width: #(''50'')'.
			'    d #add: #()'. '  b #add: #()' }

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testNodeSelectedCallback [
	| presenter selected |
	selected := OrderedCollection new.
	presenter := self openTree.
	presenter whenNodeSelectedDo: [ :node | selected add: node ].
	presenter selectNodeAtPath: #( 1 ).
	self assert: selected notEmpty.
	self assert: selected last treeLabel equals: 'a [expand: false]'

]

{ #category : 'tests' }
DdComponentTreePresenterTest >> testPresenterShowsRootOfRealClass [
	| presenter |
	presenter := DdComponentTreePresenter onClass: DdDesignerPresenter.
	self assert: presenter treePresenter roots size equals: 1

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testRefresh [
	"Refresh picks up external change."

	| presenter labels |
	presenter := self openTree.
	(DdLayoutEditor forClass: self presenterClass)
		moveDownAt: #( 1 );
		applyTo: self presenterClass.
	presenter refresh.
	labels := presenter treePresenter roots first children collect: [
		          :each | each treeLabel ].
	self
		assert: labels asArray
		equals: #( 'b' 'a [expand: false]' 'Horizontal box' )

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testSelectNodeAtPath [
	"Wrap button state."

	| presenter |
	presenter := self openTree.
	presenter selectNodeAtPath: #(  ).
	self deny: presenter wrapButton isEnabled.
	presenter selectNodeAtPath: #( 1 ).
	self assert: presenter wrapButton isEnabled

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testStaleTreeIsRejected [
	| presenter |
	presenter := self openTree.
	presenter selectNodeAtPath: #( 1 ).
	"someone edits the class behind the tree's back"
	(DdLayoutEditor forClass: self presenterClass)
		removeAt: #( 1 );
		applyTo: self presenterClass.
	presenter deleteSelection.
	self assert: notifications size equals: 1.
	self
		assert: self currentTreeLines
		equals:
			{ 'Box #newTopToBottom spacing:'. '  b #add: #()'. '  Box #newLeftToRight'.
			'    c #add:width: #(''50'')'. '    d #add: #()' }

]

{ #category : 'tests - actions' }
DdComponentTreePresenterTest >> testWrapSelection [
	"Wrap via tree."

	| presenter |
	presenter := self openTree.
	presenter selectNodeAtPath: #( 2 ).
	presenter selectContainerKind: #horizontalBox.
	presenter wrapSelection.
	self assertNoNotifications.
	self assert: presenter selectedNode path equals: #( 2 ).
	self
		assert: presenter selectedNode treeLabel
		equals: 'Horizontal box (spacing: 4)'.
	self
		assert: self currentTreeLines
		equals:
			{ 'Box #newTopToBottom spacing:'. '  a #add:expand: #(''false'')'.
			'  Box #newLeftToRight spacing:'. '    b #add: #()'.
			'  Box #newLeftToRight'. '    c #add:width: #(''50'')'.
			'    d #add: #()' }

]
