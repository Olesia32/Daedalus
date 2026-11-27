"
Stands in for the designer in front of a DdDragController: answers what the controller asks (drop target, palette, resize handles) and records what it reports (drops, palette drops, resizes).
"
Class {
	#name : 'DdFakeDragHost',
	#superclass : 'Object',
	#instVars : [
		'target',
		'drops',
		'mapAvailable',
		'paletteArea',
		'descriptor',
		'paletteDrops',
		'handleRect',
		'resizes',
		'snapper'
	],
	#category : 'Daedalus-Tests-Support',
	#package : 'Daedalus-Tests',
	#tag : 'Support'
}

{ #category : 'dragging' }
DdFakeDragHost >> canvasMap [

	^ mapAvailable ifTrue: [ self ]

]

{ #category : 'accessing' }
DdFakeDragHost >> descriptor: anObject [
	descriptor := anObject

]

{ #category : 'dragging' }
DdFakeDragHost >> dragDropped: arg1 on: arg2 [

	drops add: arg1 -> arg2

]

{ #category : 'dragging' }
DdFakeDragHost >> dropTargetAt: arg1 dragging: arg2 [

	^ target

]

{ #category : 'accessing' }
DdFakeDragHost >> drops [

	^ drops

]

{ #category : 'accessing' }
DdFakeDragHost >> handleRect: aRectangle [
	"The selected widget, with all eight resize handles on it."
	handleRect := aRectangle

]

{ #category : 'initialization' }
DdFakeDragHost >> initialize [
	super initialize.
	drops := OrderedCollection new.
	paletteDrops := OrderedCollection new.
	resizes := OrderedCollection new.
	mapAvailable := true

]

{ #category : 'accessing' }
DdFakeDragHost >> mapAvailable: arg1 [

	mapAvailable := arg1

]

{ #category : 'accessing' }
DdFakeDragHost >> paletteArea: aRectangle [
	paletteArea := aRectangle

]

{ #category : 'dragging' }
DdFakeDragHost >> paletteContainsPoint: aPoint [
	^ paletteArea notNil and: [ paletteArea containsPoint: aPoint ]

]

{ #category : 'dragging' }
DdFakeDragHost >> paletteDragDescriptor [
	^ descriptor

]

{ #category : 'dragging' }
DdFakeDragHost >> paletteDropped: aDescriptor on: aDropTarget [
	paletteDrops add: aDescriptor -> aDropTarget

]

{ #category : 'accessing' }
DdFakeDragHost >> paletteDrops [
	^ paletteDrops

]

{ #category : 'resizing' }
DdFakeDragHost >> resizeHandleAt: aPoint [
	^ handleRect ifNotNil: [
		  DdResizeHandles handleAt: aPoint for: handleRect names: DdResizeHandles allHandleNames ]

]

{ #category : 'resizing' }
DdFakeDragHost >> resizeSnapperFor: aPath [
	^ snapper

]

{ #category : 'resizing' }
DdFakeDragHost >> resized: aPath handle: aHandleName from: anOldRectangle to: aNewRectangle [
	resizes add: { aPath. aHandleName. anOldRectangle. aNewRectangle }

]

{ #category : 'accessing' }
DdFakeDragHost >> resizes [
	^ resizes

]

{ #category : 'resizing' }
DdFakeDragHost >> selectedNodePath [
	^ #( 1 2 )

]

{ #category : 'resizing' }
DdFakeDragHost >> selectedWidgetRectangle [
	^ handleRect

]

{ #category : 'accessing' }
DdFakeDragHost >> snapper: aSnapper [
	snapper := aSnapper

]

{ #category : 'accessing' }
DdFakeDragHost >> target: arg1 [

	target := arg1

]
