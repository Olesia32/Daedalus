"
I am signalled when a form description does not fit the format: unknown widget types or layout kinds, missing keys,
wrong values. I carry every problem found, so they can all be sent back to the model in one repair request.

### Hierarchy
`Error`
`DdFormSpecError` (this is me)

### Instance Variables
- _problems_: `Collection` of `String` — one line per problem, with the path where it was found

### Public API
- `DdFormSpecError class>>#signalProblems:` — signals me with the given problems
"
Class {
	#name : 'DdFormSpecError',
	#superclass : 'Error',
	#instVars : [
		'problems'
	],
	#category : 'Daedalus-AI',
	#package : 'Daedalus-AI'
}

{ #category : 'signalling' }
DdFormSpecError class >> signalProblems: aCollection [

	^ self new
		  problems: aCollection;
		  signal
]

{ #category : 'accessing' }
DdFormSpecError >> messageText [

	^ 'The form description has ' , self problems size printString
	  , ' problem(s):' , String cr , (String cr join: self problems)
]

{ #category : 'accessing' }
DdFormSpecError >> problems [

	^ problems ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
DdFormSpecError >> problems: aCollection [

	problems := aCollection asArray
]
