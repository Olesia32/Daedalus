"
I represent a single unary message of the form `varName selector`. For toggle-style selectors such as beWrapWord / beNotWrapWord I also
remove the semantic opposite before inserting the new call.

### Hierarchy
`Object`
`DdPresenterProperties`
`DdUnaryProperties` (this is me)

### Instance Variables
- _selector_: `String` — the unary selector to send, e.g. `'beWrapWord'`
"
Class {
	#name : 'DdUnaryProperties',
	#superclass : 'DdPresenterProperties',
	#instVars : [
		'selector',
		'oppositeSelector',
		'state'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'accessing' }
DdUnaryProperties >> applyTo: aPresenter [
	"state true -> send selector; state false -> send oppositeSelector, if there is one
	 (e.g. bold / notBold), so unchecking a box also updates the live preview."

	| sel |
	sel := state ifTrue: [ selector ] ifFalse: [ oppositeSelector ].
	sel ifNil: [ ^ self ].
	[ aPresenter perform: sel asSymbol ] on: Error do: [ :e | ]

]

{ #category : 'accessing' }
DdUnaryProperties >> initialize [ 
    super initialize.
    state := true.
    oppositeSelector := nil.
]

{ #category : 'accessing' }
DdUnaryProperties >> oppositeSelector: aString [ 
    oppositeSelector := aString
]

{ #category : 'translating' }
DdUnaryProperties >> patchSource: anAst [
	"Removes any existing call to selector or its opposite from anAst. If state is true, adds a fresh
	call after the last line of the variable."

	| toRemove |
	toRemove := anAst body statements select: [ :stmt |
		            stmt isMessage and: [
			            stmt receiver isVariable and: [
				            stmt receiver name = varName and: [
					            stmt selector = selector or: [
						            oppositeSelector notNil and: [ stmt selector = oppositeSelector ] ] ] ] ] ].
	toRemove do: [ :node | anAst body removeNode: node ].
	state == true ifFalse: [ ^ anAst ].
	self insertStatement: (OCParser parseExpression: varName , ' ' , selector) into: anAst.
	^ anAst

]

{ #category : 'accessing' }
DdUnaryProperties >> selector: aString [ 
	selector := aString
]

{ #category : 'accessing' }
DdUnaryProperties >> state: aBoolean [ 
    state := aBoolean
]
