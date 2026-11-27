"
I represent a `DdAbsoluteLayout` in the layout model. My children are not ordered: each one is placed at a position and,
optionally, with an extent, so I accept drops at a point and offer all eight resize handles on a child.

### Hierarchy
`Object`
`DdLayoutNode`
`DdBoxNode`
`DdAbsoluteNode` (this is me)
"
Class {
	#name : 'DdAbsoluteNode',
	#superclass : 'DdBoxNode',
	#category : 'Daedalus-Daedalus-LayoutModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-LayoutModel'
}

{ #category : 'testing' }
DdAbsoluteNode >> acceptsPointDrops [

	^ true
]

{ #category : 'constraints' }
DdAbsoluteNode >> addMessageFor: arg1 values: arg2 [

	| tmp1 tmp2 tmp3 |
	tmp1 := arg2 at: #position.
	tmp2 := arg2 at: #extent.
	tmp3 := {
		        arg1 addMessage arguments first.
		        (OCParser parseExpression: tmp1 printString) }.
	tmp2 ifNotNil: [
		tmp3 := tmp3 , { (OCParser parseExpression: tmp2 printString) } ].
	^ OCMessageNode
		  receiver: (OCVariableNode named: 'layout')
		  selector:
		  (tmp2 ifNil: [ #add:atPoint: ] ifNotNil: [ #add:atPoint:extent: ])
		  arguments: tmp3
]

{ #category : 'testing' }
DdAbsoluteNode >> canAcceptChild [
"An absolute child's position (and optional extent) is carried entirely in its own add-message
(add:atPoint:[extent:]/add:bounds:/plain add:), the same way a grid cell is - so, like a grid, this
is deliberately excluded from the generic index-based insert/move/drag pipeline. Use
DdLayoutEditor>>insertAbsoluteWidget:into:atPoint:extent: instead, once that slice lands."

	^ false
]

{ #category : 'resizing' }
DdAbsoluteNode >> childResizeHandles [

	^ DdResizeHandles allHandleNames
]

{ #category : 'testing' }
DdAbsoluteNode >> childrenAreOrdered [
"The drawing order still matters (last added is on top), but position among siblings carries no
layout meaning the way it does in a box - same reasoning as a grid cell."

	^ false
]

{ #category : 'constraints' }
DdAbsoluteNode >> constraintPropertiesFor: arg1 [

	^ {
		  (DdConstraintProperty
			   key: #position
			   label: 'Position (x@y)'
			   kind: #point
			   default: 0 @ 0).
		  (DdConstraintProperty
			   key: #extent
			   label: 'Size (width@height)'
			   kind: #point
			   default: nil) }
]

{ #category : 'constraints' }
DdAbsoluteNode >> constraintValuesOf: aChild [
"Reads add:, add:atPoint:, add:atPoint:extent:, add:bounds: and add:withConstraints: with
position:/extent:/bounds: in the block."

	| message values point rectangle |
	message := aChild addMessage.
	values := Dictionary new.
	values
		at: #position put: 0 @ 0;
		at: #extent put: nil.
	message selector = #add: ifTrue: [ ^ values ].
	message selector = #add:bounds: ifTrue: [
			rectangle := DdLayoutNode rectangleFromNode:
				             message arguments second.
			rectangle ifNil: [ ^ nil ].
			^ values
				  at: #position put: rectangle origin rounded;
				  at: #extent put: rectangle extent rounded;
				  yourself ].
	message selector = #add:withConstraints: ifTrue: [
			(DdLayoutNode blockMessagesOf: message arguments second)
				ifNil: [ ^ nil ]
				ifNotNil: [ :messages |
						messages do: [ :each |
								each selector = #position: ifTrue: [
										point := DdLayoutNode pointFromNode: each arguments first.
										point ifNil: [ ^ nil ].
										values at: #position put: point rounded ].
								each selector = #extent: ifTrue: [
										point := DdLayoutNode pointFromNode: each arguments first.
										point ifNil: [ ^ nil ].
										values at: #extent put: point rounded ].
								each selector = #bounds: ifTrue: [
										rectangle := DdLayoutNode rectangleFromNode:
											             each arguments first.
										rectangle ifNil: [ ^ nil ].
										values
											at: #position put: rectangle origin rounded;
											at: #extent put: rectangle extent rounded ].
								(#( #position: #extent: #bounds: ) includes: each selector)
									ifFalse: [ ^ nil ] ].
						^ values ] ].
	(#( #add:atPoint: #add:atPoint:extent: ) includes: message selector)
		ifFalse: [ ^ nil ].
	point := DdLayoutNode pointFromNode: message arguments second.
	point ifNil: [ ^ nil ].
	values at: #position put: point rounded.
	message selector = #add:atPoint:extent: ifTrue: [
			point := DdLayoutNode pointFromNode: message arguments third.
			point ifNil: [ ^ nil ].
			values at: #extent put: point rounded ].
	^ values
]

{ #category : 'editing' }
DdAbsoluteNode >> insertChildDirectly: aNode [
"Splices aNode straight into this layout's cascade and children, without the canAcceptChild guard -
mirrors DdGridNode>>insertChildDirectly:. aNode's own add-message already carries its exact
position/extent (built by the caller). Children are in drawing order (last added is on top), so
this appends."

	| message |
	message := OCMessageNode
		           receiver: cascade receiver copy
		           selector: aNode addSelector
		           arguments: aNode addMessage arguments asArray.
	message parent: cascade.
	cascade messages addLast: message.
	aNode addMessage: message.
	aNode parent: self.
	children addLast: aNode.
	^ aNode
]

{ #category : 'testing' }
DdAbsoluteNode >> isAnchorSelector: aSelector [
"removeAll is the anchor DdLayoutEditor class>>sourceForContainerKind: uses so a freshly
created, empty absolute layout's cascade never collapses to a single message - it carries no
real configuration and should not be shown as one."

	^ aSelector = #removeAll
]

{ #category : 'labels' }
DdAbsoluteNode >> kindLabel [

	^ 'Absolute'
]

{ #category : 'properties' }
DdAbsoluteNode >> layoutProperties [

	^ #(  )
]

{ #category : 'printing' }
DdAbsoluteNode >> printOn: aStream [

	aStream nextPutAll: 'Absolute'.
	propertyMessages do: [ :m |
			aStream
				space;
				nextPutAll: m selector ]
]
