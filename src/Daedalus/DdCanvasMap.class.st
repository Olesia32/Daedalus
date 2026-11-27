"
I link the layout model to the live preview: for every node path I keep the morph that shows it, found by walking the
built presenter and its layouts alongside the model. From me the canvas learns the bounds of a node, which node is under
the pointer and where a dragged item would be dropped.

### Hierarchy
`Object`
`DdCanvasMap` (this is me)

### Instance Variables
- _root_: `DdLayoutNode` — the root of the layout model
- _morphs_: `Dictionary` — node path -> its morph
- _complete_: `Boolean` — false when the live layout did not match the model, so some nodes have no morph

### Public API
- `DdCanvasMap class>>#presenter:model:` — a map of a built presenter
- `DdCanvasMap>>#boundsAt:` — the world bounds of a node
- `DdCanvasMap>>#nodeAtPoint:` — the deepest node under a point
- `DdCanvasMap>>#dropTargetAt:dragging:` — the drop target under a point
"
Class {
	#name : 'DdCanvasMap',
	#superclass : 'Object',
	#instVars : [
		'root',
		'morphs',
		'complete'
	],
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'geometry' }
DdCanvasMap class >> clipRectangleOf: aMorph [
	"The part of the world in which aMorph can be seen: the bounds of every owner that clips its
	submorphs (the scroll pane's scroller, the canvas surface), cut by each other. nil when nothing
	clips it; an empty rectangle when it is scrolled out of sight."
	| rectangle current |
	rectangle := nil.
	current := aMorph owner.
	[ current notNil and: [ current isWorldMorph not ] ] whileTrue: [
		(current clipSubmorphs or: [ current isKindOf: TransformMorph ]) ifTrue: [
			rectangle := rectangle
				ifNil: [ current boundsInWorld ]
				ifNotNil: [ rectangle intersect: current boundsInWorld ifNone: [ 0 @ 0 extent: 0 @ 0 ] ] ].
		current := current owner ].
	^ rectangle
]

{ #category : 'instance creation' }
DdCanvasMap class >> presenter: arg1 model: arg2 [

	^ self new buildFrom: arg1 model: arg2
]

{ #category : 'accessing' }
DdCanvasMap >> boundsAt: arg1 [

	| tmp1 tmp3 |
	tmp3 := tmp1 := self morphAt: arg1.
	^ tmp3 ifNotNil: [ tmp1 boundsInWorld ]
]

{ #category : 'building' }
DdCanvasMap >> buildFrom: arg1 model: arg2 [

	root := arg2.
	arg2 ifNil: [ ^ self ] ifNotNil: [ arg2 ].
	arg1 layout isSpLayout ifFalse: [
			complete := false.
			^ self ].
	self mapNode: arg2 to: arg1 layout at: #(  )
]

{ #category : 'finding' }
DdCanvasMap >> dropTargetAt: aPoint dragging: aPathOrNil [
	(self isVisiblePoint: aPoint) ifFalse: [ ^ nil ].
	^ self finder targetAt: aPoint dragging: aPathOrNil
]

{ #category : 'finding' }
DdCanvasMap >> finder [

	^ (DdDropTargetFinder
		   root: root
		   rectangles: [ :path | self boundsAt: path ])
		  gridGeometryAt: [ :path |
				  (self morphAt: path) ifNotNil: [ :morph |
						  DdGridCellGeometry fromGridMorph: morph ] ];
		  yourself
]

{ #category : 'debugging' }
DdCanvasMap >> flash [

	| tmp1 |
	tmp1 := OrderedCollection new.
	morphs keysAndValuesDo: [ :arg1 :arg2 |
			| tmp2 |
			arg2 ifNotNil: [
					tmp2 := BorderedMorph new.
					tmp2
						color: Color transparent;
						borderColor: ((root nodeAtPath: arg1) isContainerNode
								 ifTrue: [ Color blue ]
								 ifFalse: [ Color green ]);
						borderWidth: 1;
						openInWorld;
						bounds: arg2 boundsInWorld.
					tmp1 add: tmp2 ] ].
	[
		(Delay forSeconds: 3) wait.
		UIManager default defer: [ tmp1 do: [ :arg3 | arg3 delete ] ] ] fork
]

{ #category : 'initialization' }
DdCanvasMap >> initialize [

	super initialize.
	morphs := Dictionary new.
	complete := true
]

{ #category : 'accessing' }
DdCanvasMap >> isComplete [

	^ complete
]

{ #category : 'finding' }
DdCanvasMap >> isVisiblePoint: aPoint [
	"False over a part of the preview that is scrolled out of sight (the pointer is then over the
	scroll bars or another panel)."
	| clip |
	clip := (self morphAt: #(  )) ifNotNil: [ :morph | self class clipRectangleOf: morph ].
	^ clip isNil or: [ clip containsPoint: aPoint ]
]

{ #category : 'building' }
DdCanvasMap >> liveChildrenOf: aLiveItem [
"A box or paned keeps its children in an ordered list already. A grid keeps them in a
dictionary (presenter -> constraints) - detected by duck-typing (responding to #keys) rather
than a class check, since which exact Dictionary subclass Spec uses is not something to
hard-code against; this only needs to enumerate the children, in whatever order, once."

	| children |
	children := aLiveItem children.
	^ (children respondsTo: #keys)
		  ifTrue: [ children keys asOrderedCollection asArray ]
		  ifFalse: [ children ]
]

{ #category : 'building' }
DdCanvasMap >> mapNode: aNode to: aLiveItem at: aPath [

	| liveChildren |
	morphs at: aPath put: (self morphOf: aLiveItem).
	aNode children isEmpty ifTrue: [ ^ self ].
	aLiveItem isSpLayout ifFalse: [
			complete := false.
			^ self ].
	liveChildren := [ self liveChildrenOf: aLiveItem ]
		                on: Error
		                do: [ :error | nil ].
	liveChildren ifNil: [
			complete := false.
			^ self ].
	liveChildren size = aNode children size ifFalse: [
			complete := false.
			^ self ].
	1 to: liveChildren size do: [ :i |
			self
				mapNode: (aNode children at: i)
				to: (liveChildren at: i)
				at: aPath , { i } ]
]

{ #category : 'accessing' }
DdCanvasMap >> morphAt: arg1 [

	^ morphs at: arg1 ifAbsent: [ ]
]

{ #category : 'building' }
DdCanvasMap >> morphOf: arg1 [

	| tmp1 tmp3 |
	(arg1 isSpLayout or: [ arg1 respondsTo: #adapter ]) ifFalse: [ ^ nil ].
	tmp3 := tmp1 := arg1 adapter.
	^ tmp3 ifNotNil: [ tmp1 widget ]
]

{ #category : 'finding' }
DdCanvasMap >> nodeAtPoint: aPoint [
"Deepest node whose morph's world bounds contain aPoint, or nil. The reverse of boundsAt:."

	| best bestDepth |
	best := nil.
	bestDepth := -1.
	root ifNil: [ ^ nil ].
	root allNodesDo: [ :node |
			| b |
			b := self boundsAt: node path.
			(b notNil and: [ b containsPoint: aPoint ]) ifTrue: [
					node path size > bestDepth ifTrue: [
							best := node.
							bestDepth := node path size ] ] ].
	^ best ifNotNil: [ :n | n path ]
]
