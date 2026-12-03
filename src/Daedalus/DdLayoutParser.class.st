"
I build the layout model from source. I read a `defaultLayout` method (or a stand-alone expression) and turn every layout
cascade into a container node of the matching kind, every presenter variable into a `DdWidgetNode`, and anything else
into a `DdOpaqueNode`. A method written one message per statement is first folded by `DdCascadeReconstructor`.

### Hierarchy
`Object`
`DdLayoutParser` (this is me)

### Public API
- `DdLayoutParser>>#parseMethodSource:` — the root node of a method
- `DdLayoutParser>>#parseExpressionSource:` — the root node of an expression, or nil
"
Class {
	#name : 'DdLayoutParser',
	#superclass : 'Object',
	#category : 'Daedalus-Daedalus-Services',
	#package : 'Daedalus',
	#tag : 'Daedalus-Services'
}

{ #category : 'parsing' }
DdLayoutParser >> cascadeForChain: anExpression [
	"A layout written without a cascade - SpBoxLayout newTopToBottom, SpBoxLayout newTopToBottom
	spacing: 5, (SpBoxLayout newTopToBottom add: a) yourself - as the cascade the designer edits
	(factory m1; m2; ...; yourself). nil when anExpression is not such a chain."

	| chain current factory messages |
	anExpression isMessage ifFalse: [ ^ nil ].
	chain := OrderedCollection new.
	current := anExpression.
	[ current isMessage and: [ (self isLayoutFactory: current) not ] ] whileTrue: [
		chain addFirst: current.
		current := current receiver ].
	(self isLayoutFactory: current) ifFalse: [ ^ nil ].
	factory := current copy.
	messages := OrderedCollection new.
	chain do: [ :each |
		each selector = #yourself ifFalse: [
			messages add: (OCMessageNode
					 receiver: factory
					 selector: each selector
					 arguments: (each arguments collect: [ :arg | arg copy ])) ] ].
	messages add: (OCMessageNode receiver: factory selector: #yourself arguments: #(  )).
	^ OCCascadeNode messages: messages

]

{ #category : 'parsing' }
DdLayoutParser >> containerClassFor: anExpression [
"The node class for a layout cascade we understand, or nil."

	| receiver name |
	anExpression isCascade ifFalse: [ ^ nil ].
	receiver := anExpression receiver.
	(receiver isMessage and: [ receiver receiver isVariable ]) ifFalse: [
		^ nil ].
	name := receiver receiver name.
	name = 'SpBoxLayout' ifTrue: [ ^ DdBoxNode ].
	name = 'SpGridLayout' ifTrue: [ ^ DdGridNode ].
	name = 'DdAbsoluteLayout' ifTrue: [ ^ DdAbsoluteNode ].
	name = 'SpScrollableLayout' ifTrue: [ ^ DdScrollNode ].
	name = 'SpOverlayLayout' ifTrue: [ ^ DdOverlayNode ].
	name = 'SpFrameLayout' ifTrue: [ ^ DdFrameNode ].
	name = 'SpPanedLayout' ifTrue: [ "first:/second: mixed with add: has no clear order - left unreadable"
			^ ((self hasPositionalMessages: anExpression) and: [
					   anExpression messages anySatisfy: [ :each |
						   each selector beginsWith: 'add:' ] ])
				  ifTrue: [ nil ]
				  ifFalse: [ DdPanedNode ] ].
	^ nil
]

{ #category : 'parsing' }
DdLayoutParser >> hasPositionalMessages: aCascade [
	^ aCascade messages anySatisfy: [ :each |
			  #( #first: #second: #replaceFirst: #replaceSecond: ) includes:
				  each selector ]
]

{ #category : 'testing' }
DdLayoutParser >> isAddMessage: aMessage [
	^ (aMessage selector beginsWith: 'add:') and: [
		  aMessage arguments notEmpty ]
]

{ #category : 'testing' }
DdLayoutParser >> isBoxCascade: anExpression [
	| receiver |
	anExpression isCascade ifFalse: [ ^ false ].
	receiver := anExpression receiver.
	^ receiver isMessage and: [
			  receiver receiver isVariable and: [
				  receiver receiver name = 'SpBoxLayout' ] ]
]

{ #category : 'parsing' }
DdLayoutParser >> isLayoutFactory: aNode [
	"SpBoxLayout newTopToBottom, SpGridLayout new ... - a layout class sent a unary message."

	^ aNode isMessage and: [
		  aNode arguments isEmpty and: [
			  aNode receiver isVariable and: [
				  #( 'SpBoxLayout' 'SpGridLayout' 'DdAbsoluteLayout' 'SpScrollableLayout' 'SpOverlayLayout'
				     'SpFrameLayout' 'SpPanedLayout' ) includes: aNode receiver name ] ] ]

]

{ #category : 'parsing' }
DdLayoutParser >> parseBox: aCascade addMessage: aMessage [
	| box |
	box := DdBoxNode new
		       cascade: aCascade;
		       addMessage: aMessage;
		       factorySelector: aCascade receiver selector;
		       yourself.
	aCascade messages do: [ :each |
			(self isAddMessage: each)
				ifTrue: [
						box addChild:
							(self parseExpression: each arguments first addMessage: each) ]
				ifFalse: [
				each selector = #yourself ifFalse: [ box addPropertyMessage: each ] ] ].
	^ box
]

{ #category : 'parsing' }
DdLayoutParser >> parseContainer: aClass cascade: aCascade addMessage: aMessage [
"Which messages add a child is up to the container (add:... for most, child:/addOverlay: for
scroll and overlay)."

	| container |
	container := aClass new
		             cascade: aCascade;
		             addMessage: aMessage;
		             factorySelector: aCascade receiver selector;
		             yourself.
	container normalizeCascade.
	aCascade messages do: [ :each |
			(container isChildMessage: each)
				ifTrue: [
						container addChild:
							(self parseExpression: each arguments first addMessage: each) ]
				ifFalse: [
						(each selector = #yourself or: [
							 container isAnchorSelector: each selector ]) ifFalse: [
							container addPropertyMessage: each ] ] ].
	^ container
]

{ #category : 'parsing' }
DdLayoutParser >> parseExpression: anExpression addMessage: aMessage [

	| expression containerClass cascade |
	expression := anExpression.
	(self containerClassFor: expression) ifNil: [
		cascade := self cascadeForChain: expression.
		cascade ifNotNil: [
			expression parent ifNotNil: [ :parent | parent replaceNode: expression withNode: cascade ].
			expression := cascade ] ].
	containerClass := self containerClassFor: expression.
	containerClass ifNotNil: [
		^ self parseContainer: containerClass cascade: expression addMessage: aMessage ].
	(expression isVariable and: [ aMessage notNil ]) ifTrue: [
		^ DdWidgetNode new
			  addMessage: aMessage;
			  yourself ].
	^ DdOpaqueNode new
		  expression: expression;
		  addMessage: aMessage;
		  yourself

]

{ #category : 'parsing' }
DdLayoutParser >> parseExpressionSource: aString [ 
	"Parses aString as a stand-alone expression (no method pattern, no return statement).
	Answers nil when it cannot be parsed at all."

	| expression |
	expression := [ OCParser parseExpression: aString ]
		on: Error
		do: [ :e | ^ nil ].
	^ self parseExpression: expression addMessage: nil
]

{ #category : 'parsing' }
DdLayoutParser >> parseMethodNode: aMethodNode [

	| return expression reconstructedSource |
	return := aMethodNode body statements
		          detect: [ :each | each isReturn ]
		          ifNone: [ ^ nil ].
	expression := return value.
	reconstructedSource := DdCascadeReconstructor
		                       reconstructedRootSourceFor: aMethodNode.
	reconstructedSource ifNotNil: [
		expression := OCParser parseExpression: reconstructedSource ].
	^ self parseExpression: expression addMessage: nil
]

{ #category : 'parsing' }
DdLayoutParser >> parseMethodSource: aString [ 
	"Parses aString as a defaultLayout method (temps, statements, an explicit ^ return).
	When aString is instead a bare expression with no method pattern/return - as produced by
	DdCascadeReconstructor reconstructedRootSourceFor: - falls back to parsing it as an expression."

	| methodResult |
	methodResult := [ self parseMethodNode: (RBParser parseMethod: aString) ]
		on: Error
		do: [ :e | nil ].
	^ methodResult ifNotNil: [ methodResult ]
	  ifNil: [ self parseExpressionSource: aString ]
]
