Class {
	#name : 'DdPanedNodeTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'helpers' }
DdPanedNodeTest >> childrenOf: aSource [
	^ (DdLayoutParser new parseMethodSource: aSource) children

]

{ #category : 'tests' }
DdPanedNodeTest >> testConstraintPropertiesFor [
	"Children have no constraints of their own."
	"The slider shares the space: there is nothing to set on a child."
	| paned |
	paned := self parse: 'SpPanedLayout newLeftToRight add: a; add: b; yourself'.
	self assert: (paned constraintPropertiesFor: paned children first) isEmpty

]

{ #category : 'tests' }
DdPanedNodeTest >> testHorizontalPanedHandlesFaceTheSlider [
	| children |
	children := self childrenOf: 'defaultLayout
	^ SpPanedLayout newLeftToRight add: a; add: b; yourself'.
	self assert: children first resizeHandles equals: #( #right ).
	self assert: children second resizeHandles equals: #( #left )

]

{ #category : 'tests' }
DdPanedNodeTest >> testLabels [
	| e |
	e := DdLayoutEditor on: self panedFixture.
	self
		assert: e root children first treeLabel
		equals: 'Horizontal paned (positionOfSlider: 0.3)'.
	self
		assert: e root children second treeLabel
		equals: 'c [expand: false]'

]

{ #category : 'tests' }
DdPanedNodeTest >> testPanedWithOneChildHasNoHandles [
	self
		assert: (self childrenOf: 'defaultLayout
	^ SpPanedLayout newLeftToRight add: a; yourself') first resizeHandles
		equals: #(  )

]

{ #category : 'tests' }
DdPanedNodeTest >> testVerticalPanedHandlesFaceTheSlider [
	| children |
	children := self childrenOf: 'defaultLayout
	^ SpPanedLayout newTopToBottom add: a; add: b; yourself'.
	self assert: children first resizeHandles equals: #( #bottom ).
	self assert: children second resizeHandles equals: #( #top )

]
