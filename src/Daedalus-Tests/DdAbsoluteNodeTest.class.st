Class {
	#name : 'DdAbsoluteNodeTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'tests' }
DdAbsoluteNodeTest >> testAcceptsPointDrops [
	"Children get all handles and drops are points."
	| absolute |
	absolute := self parse: 'DdAbsoluteLayout new add: a atPoint: 1 @ 1; yourself'.
	self assert: absolute children first resizeHandles equals: DdResizeHandles allHandleNames.
	self assert: absolute acceptsPointDrops.
	self deny: absolute acceptsCellDrops

]

{ #category : 'tests' }
DdAbsoluteNodeTest >> testEmptyAbsoluteTemplateHasAPlainLabel [
	"removeAll is the anchor for keeping the cascade valid, not a real property - it must not show
	up in the tree label."
	| root |
	root := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ ' , (DdLayoutEditor sourceForContainerKind: #absolute).
	self assert: root treeLabel equals: 'Absolute'

]
