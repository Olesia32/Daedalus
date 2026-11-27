"
I describe one constraint a child has in its container, e.g. expand, fill or padding in a box, a cell in a grid, a
position in an absolute layout: its key, the label shown in the Layout tab, the kind of value, the default and the
choices of a list. I check the values given to me.

### Hierarchy
`Object`
`DdConstraintProperty` (this is me)

### Instance Variables
- _key_: `Symbol` — the name of the constraint in the model
- _label_: `String` — the label shown to the user
- _kind_: `Symbol` — the kind of value (#boolean, #number, #point or #choice)
- _default_: `Object` — the value when the code says nothing
- _choices_: `Collection` — the allowed values of a #choice constraint
"
Class {
	#name : 'DdConstraintProperty',
	#superclass : 'Object',
	#instVars : [
		'key',
		'label',
		'kind',
		'default',
		'choices'
	],
	#category : 'Daedalus-Daedalus-LayoutModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-LayoutModel'
}

{ #category : 'instance creation' }
DdConstraintProperty class >> key: arg1 label: arg2 choices: arg3 default: arg4 [

	^ self new
		  setKey: arg1
		  label: arg2
		  kind: #choice
		  default: arg4
		  choices: arg3
]

{ #category : 'instance creation' }
DdConstraintProperty class >> key: arg1 label: arg2 kind: arg3 default: arg4 [

	^ self new
		  setKey: arg1
		  label: arg2
		  kind: arg3
		  default: arg4
		  choices: nil
]

{ #category : 'accessing' }
DdConstraintProperty >> choices [

	^ choices
]

{ #category : 'accessing' }
DdConstraintProperty >> default [

	^ default
]

{ #category : 'accessing' }
DdConstraintProperty >> key [

	^ key
]

{ #category : 'accessing' }
DdConstraintProperty >> kind [

	^ kind
]

{ #category : 'accessing' }
DdConstraintProperty >> label [

	^ label
]

{ #category : 'printing' }
DdConstraintProperty >> printOn: arg1 [

	arg1
		nextPutAll: 'Constraint ';
		nextPutAll: label
]

{ #category : 'initialization' }
DdConstraintProperty >> setKey: arg1 label: arg2 kind: arg3 default: arg4 choices: arg5 [

	key := arg1.
	label := arg2.
	kind := arg3.
	default := arg4.
	choices := arg5
]

{ #category : 'validating' }
DdConstraintProperty >> validate: arg1 [

	arg1
		ifNil: [
				default ifNotNil: [ ^ self error: label , ' cannot be empty' ].
				^ self ]
		ifNotNil: [ arg1 ].
	kind = #boolean ifTrue: [
			(#( true false ) includes: arg1) ifFalse: [
				^ self error: label , ' must be true or false' ].
			^ self ].
	nil.
	kind = #number ifTrue: [
			(arg1 isInteger and: [ arg1 >= 0 ]) ifFalse: [
				^ self error: label , ' must be a whole number, 0 or more' ].
			^ self ].
	nil.
	kind = #point ifTrue: [
			((arg1 isKindOf: Point) and: [
				 arg1 x isInteger and: [ arg1 y isInteger ] ]) ifFalse: [
				^ self error: label , ' must be written as x@y with whole numbers' ].
			^ self ].
	nil.
	kind = #choice ifTrue: [
			(choices includes: arg1) ifFalse: [
				^ self error: label , ' must be one of ' , choices printString ] ]
]
