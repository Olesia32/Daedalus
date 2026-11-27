Class {
	#name : 'DdCanvasMapTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'helpers' }
DdCanvasMapTest >> isMorph: aMorph inside: anAncestor [
	| current |
	current := aMorph owner.
	[ current notNil ] whileTrue: [
			current == anAncestor ifTrue: [ ^ true ].
			current := current owner ].
	^ false

]

{ #category : 'tests' }
DdCanvasMapTest >> testClipRectangleOf [
	"Clip rectangle is where owners clip."
	| outer middle inner |
	outer := Morph new
		bounds: (0 @ 0 extent: 100 @ 100);
		clipSubmorphs: true;
		yourself.
	middle := Morph new
		bounds: (0 @ 0 extent: 300 @ 300);
		yourself.
	inner := Morph new
		bounds: (50 @ 50 extent: 100 @ 100);
		yourself.
	outer addMorph: middle.
	middle addMorph: inner.
	self assert: (DdCanvasMap clipRectangleOf: inner) equals: (0 @ 0 corner: 100 @ 100).
	self assert: (DdCanvasMap clipRectangleOf: outer) isNil

]

{ #category : 'tests' }
DdCanvasMapTest >> testMapsGridChildren [
	| presenter root map |
	self presenterClass compile: 'defaultLayout
	^ SpGridLayout new
		  columnSpacing: 4;
		  add: a atPoint: 1 @ 1;
		  add: b atPoint: 2 @ 1;
		  yourself'.
	presenter := self buildPresenter.
	root := (DdLayoutEditor forClass: self presenterClass) root.
	map := DdCanvasMap presenter: presenter model: root.
	self assert: map isComplete.
	self assert: (map morphAt: #( 1 )) == (presenter instVarNamed: 'a') adapter widget.
	self assert: (map morphAt: #( 2 )) == (presenter instVarNamed: 'b') adapter widget.
	self assert: (map morphAt: #(  )) notNil

]

{ #category : 'tests' }
DdCanvasMapTest >> testMapsNodesToTheirMorphs [
	| presenter root map |
	presenter := self buildPresenter.
	root := (DdLayoutEditor forClass: self presenterClass) root.
	map := DdCanvasMap presenter: presenter model: root.
	self assert: map isComplete.
	self assert:
		(map morphAt: #( 1 ))
		== (presenter instVarNamed: 'a') adapter widget.
	self assert:
		(map morphAt: #( 2 ))
		== (presenter instVarNamed: 'b') adapter widget.
	self assert: (map morphAt: #( 3 1 ))
		== (presenter instVarNamed: 'c') adapter widget.
	self assert: (map morphAt: #( 3 2 ))
		== (presenter instVarNamed: 'd') adapter widget.
	self assert: (map morphAt: #( 3 )) notNil.
	self assert: (map morphAt: #(  )) notNil.
	self deny: (map morphAt: #( 3 )) == (map morphAt: #(  ))

]

{ #category : 'tests' }
DdCanvasMapTest >> testMorphAt [
	"Container morphs contain their children."
	| presenter root map |
	presenter := self buildPresenter.
	root := (DdLayoutEditor forClass: self presenterClass) root.
	map := DdCanvasMap presenter: presenter model: root.
	self assert:
		(self isMorph: (map morphAt: #( 3 1 )) inside: (map morphAt: #( 3 ))).
	self assert:
		(self isMorph: (map morphAt: #( 3 )) inside: (map morphAt: #(  ))).
	self assert:
		(self isMorph: (map morphAt: #( 1 )) inside: (map morphAt: #(  )))

]

{ #category : 'tests' }
DdCanvasMapTest >> testNodeAtPoint [
	"Node at point picks deepest match."
	| presenter root map |
	presenter := self buildPresenter.
	root := (DdLayoutEditor forClass: self presenterClass) root.
	map := DdCanvasMap presenter: presenter model: root.
	self
		assert: (map nodeAtPoint: (map boundsAt: #( 3 2 )) center)
		equals: #( 3 2 ).
	self assert: (map nodeAtPoint: 1000 @ 1000) isNil

]
