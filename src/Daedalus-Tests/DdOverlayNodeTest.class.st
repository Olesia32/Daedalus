Class {
	#name : 'DdOverlayNodeTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'tests' }
DdOverlayNodeTest >> testAddMessageForValues [
	"Only start and end are written."
	"Center is Spec's default. The block must name the alignment in full - hAlignEnd - or the
	constraint is lost."
	| overlay message |
	overlay := self parse: 'SpOverlayLayout new child: a; addOverlay: b; yourself'.
	message := overlay
		           addMessageFor: overlay children second
		           values: (Dictionary newFrom: { #hAlign -> #end. #vAlign -> #center }).
	self assert: message selector equals: #addOverlay:withConstraints:.
	self assert: (message arguments second formattedCode includesSubstring: 'hAlignEnd').
	self deny: (message arguments second formattedCode includesSubstring: 'vAlign').
	message := overlay
		           addMessageFor: overlay children second
		           values: (Dictionary newFrom: { #hAlign -> #center. #vAlign -> #center }).
	self assert: message selector equals: #addOverlay:

]

{ #category : 'tests' }
DdOverlayNodeTest >> testChildrenHaveNoResizeHandles [
	| overlay |
	overlay := self parse: 'SpOverlayLayout new child: a; addOverlay: b; yourself'.
	self assert: overlay children first resizeHandles equals: #(  ).
	self assert: overlay children second resizeHandles equals: #(  )

]

{ #category : 'tests' }
DdOverlayNodeTest >> testConstraintValuesOf [
	"Alignment written in a block is read back; anything else in the block cannot be edited."
	| overlay |
	overlay := self parse: 'SpOverlayLayout new
		child: a;
		addOverlay: b withConstraints: [ :constraints | constraints hAlignStart; vAlignEnd ];
		addOverlay: c withConstraints: [ :constraints | constraints beNotResizable ];
		yourself'.
	self
		assert: (overlay constraintValuesOf: overlay children second)
		equals: (Dictionary newFrom: { #hAlign -> #start. #vAlign -> #end }).
	self assert: (overlay constraintValuesOf: overlay children third) isNil

]

{ #category : 'tests' }
DdOverlayNodeTest >> testMainChildHasNoConstraintsOverlaysAreAligned [
	| overlay |
	overlay := self parse: 'SpOverlayLayout new child: a; addOverlay: b; yourself'.
	self assert: (overlay constraintPropertiesFor: overlay children first) isEmpty.
	self assert: (overlay constraintValuesOf: overlay children first) isEmpty.
	self
		assert: (overlay constraintValuesOf: overlay children second)
		equals: (Dictionary newFrom: { #hAlign -> #center. #vAlign -> #center })

]
