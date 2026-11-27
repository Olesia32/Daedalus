Class {
	#name : 'DdLayoutNodeTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'private' }
DdLayoutNodeTest >> containerAt: aPoint [
	| rectangles |
	rectangles := self selectionRectangles.
	^ self selectionTree
		deepestContainerContaining: aPoint
		rectangles: [ :path | rectangles at: path ifAbsent: [ nil ] ]

]

{ #category : 'fixtures' }
DdLayoutNodeTest >> selectionRectangles [
	"root 0@0-400@300, a on top, the horizontal box below it holding b and a grid."
	^ Dictionary new
		at: #(  ) put: (0 @ 0 corner: 400 @ 300);
		at: #( 1 ) put: (0 @ 0 corner: 400 @ 100);
		at: #( 2 ) put: (0 @ 100 corner: 400 @ 300);
		at: #( 2 1 ) put: (0 @ 100 corner: 200 @ 300);
		at: #( 2 2 ) put: (200 @ 100 corner: 400 @ 300);
		at: #( 2 2 1 ) put: (210 @ 110 corner: 300 @ 140);
		yourself

]

{ #category : 'fixtures' }
DdLayoutNodeTest >> selectionTree [
	^ DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a;
		add: (SpBoxLayout newLeftToRight
			add: b;
			add: (SpGridLayout new add: c atPoint: 1 @ 1; yourself);
			yourself);
		yourself'

]

{ #category : 'tests' }
DdLayoutNodeTest >> testAWidgetIsNeverTheAnswer [
	"Over widget a the deepest container is the root, not a."
	self assert: (self containerAt: 50 @ 50) equals: #(  )

]

{ #category : 'tests' }
DdLayoutNodeTest >> testDeepestContainerContainingRectangles [
	"Empty space of a nested grid selects the grid."
	self assert: (self containerAt: 350 @ 250) equals: #( 2 2 )

]

{ #category : 'tests' }
DdLayoutNodeTest >> testDescendants [
	| root |
	root := DdLayoutParser new parseMethodSource: self fixture.
	self assert: ((root nodeAtPath: #( 3 1 )) isDescendantOf: (root nodeAtPath: #( 3 ))).
	self assert: ((root nodeAtPath: #( 3 1 )) isDescendantOf: root).
	self deny: ((root nodeAtPath: #( 1 )) isDescendantOf: (root nodeAtPath: #( 3 )))

]

{ #category : 'tests' }
DdLayoutNodeTest >> testEachContainerKindListsItsProperties [
	| root |
	root := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: (SpPanedLayout newLeftToRight add: a; add: b; yourself);
		add: (SpGridLayout new add: c atPoint: 1 @ 1; yourself);
		add: (SpScrollableLayout new child: d; yourself);
		yourself'.
	self assert: (root layoutProperties collect: [ :each | each selector ]) asArray
		equals: #( #spacing: #borderWidth: #beHomogeneous #hAlign #vAlign ).
	self assert: ((root nodeAtPath: #( 1 )) layoutProperties collect: [ :each | each selector ]) asArray
		equals: #( #positionOfSlider: ).
	self assert: (root nodeAtPath: #( 2 )) layoutProperties size equals: 7.
	self assert: (root nodeAtPath: #( 3 )) layoutProperties isEmpty

]

{ #category : 'tests' }
DdLayoutNodeTest >> testEveryContainerDescribesItsChildrenConstraints [
	| root keys |
	root := self parse: 'SpBoxLayout newTopToBottom
		add: (SpGridLayout new add: a atPoint: 1 @ 1; yourself);
		add: (DdAbsoluteLayout new add: b atPoint: 0 @ 0; yourself);
		add: (SpOverlayLayout new child: c; addOverlay: d; yourself);
		yourself'.
	keys := [ :path |
		| node |
		node := root nodeAtPath: path.
		(node parent constraintPropertiesFor: node) collect: [ :each | each key ] ].
	self assert: (keys value: #( 1 )) asArray equals: #( #expand #fill #padding #height ).
	self assert: (keys value: #( 1 1 )) asArray equals: #( #cell #span #hAlign #vAlign ).
	self assert: (keys value: #( 2 1 )) asArray equals: #( #position #extent ).
	self assert: (keys value: #( 3 1 )) isEmpty.
	self assert: (keys value: #( 3 2 )) asArray equals: #( #hAlign #vAlign )

]

{ #category : 'tests' }
DdLayoutNodeTest >> testFindWidgetNamed [

	| root |
	root := DdLayoutParser new parseMethodSource: self fixture.
	self assert: (root findWidgetNamed: 'd') path equals: #( 3 2 ).
	self assert: (root findWidgetNamed: #a) path equals: #( 1 ).
	self assert: (root findWidgetNamed: 'zzz') isNil

]

{ #category : 'tests' }
DdLayoutNodeTest >> testGridPosition [
	"A box child with a constraints block is no grid child."
	| root |
	root := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a withConstraints: [ :constraints | constraints height: 12; padding: 3 ];
		yourself'.
	self assert: root children first gridPosition isNil

]

{ #category : 'tests' }
DdLayoutNodeTest >> testMoveAndDeleteFlags [

	| root |
	root := DdLayoutParser new parseMethodSource: self fixture.
	self deny: root canDelete.
	self deny: root canMoveUp.
	self deny: root canMoveDown.
	self assert: root children first canDelete.
	self deny: root children first canMoveUp.
	self assert: root children first canMoveDown.
	self assert: root children third canMoveUp.
	self deny: root children third canMoveDown

]

{ #category : 'tests' }
DdLayoutNodeTest >> testNodeAtPath [
	| root |
	root := DdLayoutParser new parseMethodSource: self fixture.
	self assert: (root nodeAtPath: #(  )) identicalTo: root.
	self assert: (root nodeAtPath: #( 3 )) kindLabel equals: 'Horizontal box'.
	self assert: (root nodeAtPath: #( 3 2 )) varName equals: #d

]

{ #category : 'tests' }
DdLayoutNodeTest >> testOutsideEverythingIsNil [
	self assert: (self containerAt: 500 @ 500) isNil

]

{ #category : 'tests' }
DdLayoutNodeTest >> testPath [
	"Paths."

	| root |
	root := DdLayoutParser new parseMethodSource: self fixture.
	self assert: root path equals: #(  ).
	self assert: root children third path equals: #( 3 ).
	self
		assert: root children third children second path
		equals: #( 3 2 )

]

{ #category : 'tests' }
DdLayoutNodeTest >> testResizeHandles [
	"Root gets no handles."
	self
		assert: (DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpBoxLayout newTopToBottom add: a; yourself') resizeHandles
		equals: #(  )

]

{ #category : 'tests' }
DdLayoutNodeTest >> testTreeLabel [
	"Tree labels."
	| root |
	root := DdLayoutParser new parseMethodSource: self fixture.
	self assert: root treeLabel equals: 'Vertical box (spacing: 10)'.
	self
		assert: root children first treeLabel
		equals: 'a [expand: false]'.
	self assert: root children second treeLabel equals: 'b'.
	self assert: root children third treeLabel equals: 'Horizontal box'.
	self
		assert: root children third children first treeLabel
		equals: 'c [width: 50]'

]

{ #category : 'tests' }
DdLayoutNodeTest >> testWidgetNames [
	"Widget names of a subtree."
	| root |
	root := DdLayoutParser new parseMethodSource: self fixture.
	self assert: root widgetNames asArray equals: #( #a #b #c #d ).
	self assert: (root nodeAtPath: #( 3 )) widgetNames asArray equals: #( #c #d )

]
