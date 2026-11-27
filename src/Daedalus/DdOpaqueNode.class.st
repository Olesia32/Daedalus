"
I represent a part of `defaultLayout` the designer does not understand, e.g. a layout built by another method. I keep its
expression as it is, so it survives every edit, and show its source in the component tree.

### Hierarchy
`Object`
`DdLayoutNode`
`DdOpaqueNode` (this is me)

### Instance Variables
- _expression_: `OCProgramNode` — the expression as parsed
"
Class {
	#name : 'DdOpaqueNode',
	#superclass : 'DdLayoutNode',
	#instVars : [
		'expression'
	],
	#category : 'Daedalus-Daedalus-LayoutModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-LayoutModel'
}

{ #category : 'accessing' }
DdOpaqueNode >> expression [
	^ expression
]

{ #category : 'accessing' }
DdOpaqueNode >> expression: aNode [
	expression := aNode
]

{ #category : 'printing' }
DdOpaqueNode >> printOn: aStream [
	aStream
		nextPutAll: 'Opaque (';
		nextPutAll: expression class name;
		nextPut: $)
]

{ #category : 'labels' }
DdOpaqueNode >> treeLabel [
	| source |
	source := expression formattedCode withSeparatorsCompacted.
	source size > 40 ifTrue: [ source := (source first: 40) , '...' ].
	^ '<other> ' , source
]
