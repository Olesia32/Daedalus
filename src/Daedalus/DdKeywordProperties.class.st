"
I represent a single keyword message of the form `varName selector: value`. I know how to find and replace an
existing call in the AST, or insert a new one after the variable's assignment node.

### Hierarchy
`Object`
`DdPresenterProperties`
`DdGenericProperties` (this is me)

### Instance Variables
- _selector_: `String` — the keyword selector, e.g. `'items:'`
- _value_: `Object` — the argument to pass, e.g. a `String` or `Array`
"
Class {
	#name : 'DdKeywordProperties',
	#superclass : 'DdPresenterProperties',
	#instVars : [
		'selector',
		'value'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'operations' }
DdKeywordProperties >> applyTo: aPresenter [ 
"Sends selector asSymbol with value to aPresenter for immediate live preview, silently ignoring errors."
    
    aPresenter perform: selector asSymbol with: value 
]

{ #category : 'translating' }
DdKeywordProperties >> patchSource: anAst [
	"Finds every varName selector: call in anAst - as a plain statement or inside a cascade on
	varName - and replaces its argument with value; if none exists, inserts a new statement
	after the variable's assignment node."

	| matches newNode initNode |
	matches := OrderedCollection new.
	anAst body statements do: [ :stmt |
		(stmt isMessage or: [ stmt isCascade ]) ifTrue: [
			matches addAll: ((stmt isCascade
					  ifTrue: [ stmt messages ]
					  ifFalse: [ { stmt } ]) select: [ :msg |
					 msg receiver isVariable and: [
						 msg receiver name = varName and: [ msg selector = selector asSymbol ] ] ]) ] ].
	matches ifNotEmpty: [
		matches do: [ :msg | msg arguments first replaceWith: (OCParser parseExpression: self valueSource) ].
		^ anAst ].
	initNode := anAst body statements
		            detect: [ :stmt | stmt isAssignment and: [ stmt variable name = varName ] ]
		            ifNone: [ nil ].
	initNode ifNil: [ ^ anAst ].
	newNode := OCParser parseExpression: varName , ' ' , selector , ' ' , self valueSource.
	anAst body addNode: newNode after: initNode.
	^ anAst

]

{ #category : 'accessing' }
DdKeywordProperties >> selector [

	^ selector
]

{ #category : 'accessing' }
DdKeywordProperties >> selector: arg1 [

	selector := arg1
]

{ #category : 'accessing' }
DdKeywordProperties >> value1 [

	^ value
]

{ #category : 'accessing' }
DdKeywordProperties >> value: arg1 [

	value := arg1
]

{ #category : 'translating' }
DdKeywordProperties >> valueSource [
	"The argument as code."

	^ value printString

]
