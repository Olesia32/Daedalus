"
I represent a `SpScrollableLayout` in the model: a container with one child at most, which can be scrolled when it is larger.

### Hierarchy
`Object`
`DdLayoutNode`
`DdBoxNode`
`DdScrollNode` (this is me)
"
Class {
	#name : 'DdScrollNode',
	#superclass : 'DdBoxNode',
	#category : 'Daedalus-Daedalus-LayoutModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-LayoutModel'
}

{ #category : 'testing' }
DdScrollNode >> canAcceptChild [

	^ children isEmpty
]

{ #category : 'resizing' }
DdScrollNode >> childResizeHandles [

	^ #(  )
]

{ #category : 'constraints' }
DdScrollNode >> constraintPropertiesFor: arg1 [

	^ #(  )
]

{ #category : 'testing' }
DdScrollNode >> isChildMessage: arg1 [

	^ arg1 selector = #child:
]

{ #category : 'labels' }
DdScrollNode >> kindLabel [

	^ 'Scroll'
]

{ #category : 'properties' }
DdScrollNode >> layoutProperties [

	^ #(  )
]

{ #category : 'editing' }
DdScrollNode >> newAddMessageFor: arg1 [

	^ OCMessageNode
		  receiver: cascade receiver copy
		  selector: #child:
		  arguments: { arg1 addMessage arguments first }
]

{ #category : 'printing' }
DdScrollNode >> printOn: arg1 [

	arg1 nextPutAll: 'Scroll'.
	propertyMessages do: [ :arg2 |
			arg1
				space;
				nextPutAll: arg2 selector ]
]
