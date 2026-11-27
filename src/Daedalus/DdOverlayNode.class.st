"
I represent a `SpOverlayLayout` in the model: one main child and any number of overlays placed over it, each aligned
horizontally and vertically at the start, center or end.

### Hierarchy
`Object`
`DdLayoutNode`
`DdBoxNode`
`DdOverlayNode` (this is me)
"
Class {
	#name : 'DdOverlayNode',
	#superclass : 'DdBoxNode',
	#category : 'Daedalus-Daedalus-LayoutModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-LayoutModel'
}

{ #category : 'constraints' }
DdOverlayNode >> addMessageFor: aChild values: aDictionary [
	"Center is Spec's default, so only start and end are written - as the whole unary message,
	e.g. hAlignEnd."

	| argument parts |
	argument := aChild addMessage arguments first.
	parts := OrderedCollection new.
	#( #hAlign #vAlign ) do: [ :key |
		| value |
		value := aDictionary at: key ifAbsent: [ #center ].
		value = #center ifFalse: [ parts add: key asString , value asString capitalized ] ].
	parts isEmpty ifTrue: [
		^ OCMessageNode
			  receiver: (OCVariableNode named: 'layout')
			  selector: #addOverlay:
			  arguments: { argument } ].
	^ OCMessageNode
		  receiver: (OCVariableNode named: 'layout')
		  selector: #addOverlay:withConstraints:
		  arguments: {
				  argument.
				  (DdLayoutNode blockSource: parts) }

]

{ #category : 'resizing' }
DdOverlayNode >> childResizeHandles [

	^ #(  )
]

{ #category : 'constraints' }
DdOverlayNode >> constraintPropertiesFor: aChild [

	aChild addSelector = #child: ifTrue: [ ^ #(  ) ].
	^ {
		  (DdConstraintProperty
			   key: #hAlign
			   label: 'Horizontal align'
			   choices: #( #start #center #end )
			   default: #center).
		  (DdConstraintProperty
			   key: #vAlign
			   label: 'Vertical align'
			   choices: #( #start #center #end )
			   default: #center) }
]

{ #category : 'constraints' }
DdOverlayNode >> constraintValuesOf: aChild [

	| values message |
	values := Dictionary new.
	values
		at: #hAlign put: #center;
		at: #vAlign put: #center.
	message := aChild addMessage.
	message selector = #child: ifTrue: [ ^ Dictionary new ].
	message selector = #addOverlay: ifTrue: [ ^ values ].
	message selector = #addOverlay:withConstraints: ifFalse: [ ^ nil ].
	(DdLayoutNode blockMessagesOf: message arguments second)
		ifNil: [ ^ nil ]
		ifNotNil: [ :messages |
				messages do: [ :each |
						| name |
						name := each selector asString.
						((name beginsWith: 'hAlign') or: [ name beginsWith: 'vAlign' ])
							ifFalse: [ ^ nil ].
						(#( 'Start' 'Center' 'End' ) includes: (name allButFirst: 6))
							ifFalse: [ ^ nil ].
						values
							at: (name first: 6) asSymbol
							put: (name allButFirst: 6) asLowercase asSymbol ] ].
	^ values
]

{ #category : 'testing' }
DdOverlayNode >> hasMainChild [

	^ children anySatisfy: [ :arg1 | arg1 addSelector = #child: ]
]

{ #category : 'testing' }
DdOverlayNode >> isChildMessage: arg1 [

	^ #( #child: #addOverlay: #addOverlay:withConstraints: ) includes:
		  arg1 selector
]

{ #category : 'labels' }
DdOverlayNode >> kindLabel [

	^ 'Overlay'
]

{ #category : 'properties' }
DdOverlayNode >> layoutProperties [

	^ #(  )
]

{ #category : 'editing' }
DdOverlayNode >> newAddMessageFor: arg1 [

	self hasMainChild ifFalse: [
			^ OCMessageNode
				  receiver: cascade receiver copy
				  selector: #child:
				  arguments: { arg1 addMessage arguments first } ].
	(#( #addOverlay: #addOverlay:withConstraints: ) includes:
		 arg1 addSelector) ifTrue: [
			^ OCMessageNode
				  receiver: cascade receiver copy
				  selector: arg1 addSelector
				  arguments: arg1 addMessage arguments asArray ].
	nil.
	^ OCMessageNode
		  receiver: cascade receiver copy
		  selector: #addOverlay:
		  arguments: { arg1 addMessage arguments first }
]

{ #category : 'printing' }
DdOverlayNode >> printOn: arg1 [

	arg1 nextPutAll: 'Overlay'.
	propertyMessages do: [ :arg2 |
			arg1
				space;
				nextPutAll: arg2 selector ]
]
