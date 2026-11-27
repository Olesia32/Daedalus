Class {
	#name : 'DdBoxNodeTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'tests' }
DdBoxNodeTest >> testConstraintPropertiesFor [
	"Child size follows the direction."
	"A vertical box gives its children a height, a horizontal one a width."
	| vertical horizontal |
	vertical := self parse: 'SpBoxLayout newTopToBottom add: a; yourself'.
	horizontal := self parse: 'SpBoxLayout newLeftToRight add: a; yourself'.
	self assert: ((vertical constraintPropertiesFor: vertical children first) collect: [ :each | each key ]) asArray
		equals: #( #expand #fill #padding #height ).
	self assert: ((horizontal constraintPropertiesFor: horizontal children first) collect: [ :each | each key ]) asArray
		equals: #( #expand #fill #padding #width )

]

{ #category : 'tests' }
DdBoxNodeTest >> testHorizontalBoxChildGetsLeftAndRightHandles [
	self
		assert: (self handlesOfFirstChildIn: 'defaultLayout
	^ SpBoxLayout newLeftToRight add: a; yourself')
		equals: #( #left #right )

]

{ #category : 'tests' }
DdBoxNodeTest >> testKindLabel [
	"Old style factories get proper labels."
	self
		assert: (DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpBoxLayout newHorizontal add: a; yourself') kindLabel
		equals: 'Horizontal box'.
	self
		assert: (DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpPanedLayout newVertical add: a; add: b; yourself') kindLabel
		equals: 'Vertical paned'

]

{ #category : 'tests' }
DdBoxNodeTest >> testPlacedAtEndIsOfferedOnlyWhereItIsAlreadyUsed [
	| editor box |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newLeftToRight
		add: status;
		addLast: ok expand: false;
		yourself'.
	box := editor root.
	self deny: ((box constraintPropertiesFor: box children first) anySatisfy: [ :each | each key = #atEnd ]).
	self assert: ((box constraintPropertiesFor: box children second) anySatisfy: [ :each | each key = #atEnd ]).
	self assert: ((editor constraintValuesAt: #( 2 )) at: #atEnd).
	self deny: ((editor constraintValuesAt: #( 2 )) at: #expand)

]

{ #category : 'tests' }
DdBoxNodeTest >> testVerticalBoxChildGetsTopAndBottomHandles [
	self
		assert: (self handlesOfFirstChildIn: 'defaultLayout
	^ SpBoxLayout newTopToBottom add: a; yourself')
		equals: #( #top #bottom )

]
