Class {
	#name : 'DdFrameNodeTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'tests' }
DdFrameNodeTest >> testLayoutProperties [
	"Title is its only property."
	| frame |
	frame := self parse: 'SpFrameLayout new label: ''Group''; add: a; yourself'.
	self assert: frame class equals: DdFrameNode.
	self assert: (frame layoutProperties collect: [ :each | each selector ]) asArray equals: #( #label: ).
	self assert: frame children first resizeHandles equals: #(  )

]

{ #category : 'tests' }
DdFrameNodeTest >> testNewLabelFactoryIsNotReadYet [
	"SpFrameLayout newLabel: is valid Spec, but the parser knows only 'new label:', so such a frame
	is shown as opaque code. When the parser learns it, this test is to be turned around."
	self
		assert: (self parse: 'SpFrameLayout newLabel: ''Group''; add: a; yourself') class
		equals: DdOpaqueNode

]
