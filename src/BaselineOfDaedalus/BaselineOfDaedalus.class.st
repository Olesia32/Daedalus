"
I am the Metacello baseline of Daedalus. I load the core packages together with their dependency SpecComponentsLibrary,
and the tests in Daedalus-Tests. After loading I patch `SpNullApplication` so the designer can rebuild its preview without
Spec closing every window.

### Groups
- 'Core' — Daedalus-AbsoluteLayout and Daedalus
- 'Tests' — Daedalus-Tests
- 'default' — both

### Hierarchy
`BaselineOf`
`BaselineOfDaedalus` (this is me)

### Public API
- `BaselineOfDaedalus>>#baseline:` — declares the packages, their dependencies and the load groups
"
Class {
	#name : 'BaselineOfDaedalus',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfDaedalus',
	#package : 'BaselineOfDaedalus'
}

{ #category : 'baselines' }
BaselineOfDaedalus >> baseline: spec [
 
	<baseline>
	spec for: #common do: [
		spec
			baseline: 'SpecComponentsLibrary'
			with: [ spec repository: 'github://Olesia32/pharo-spec-components/src' ].

		spec
			package: 'Daedalus-AbsoluteLayout';
			package: 'Daedalus'
			with: [ spec requires: #( 'SpecComponentsLibrary' 'Daedalus-AbsoluteLayout' ) ];
			package: 'Daedalus-Tests'
			with: [ spec requires: #( 'Daedalus' ) ].

		spec
			group: 'Core' with: #( 'Daedalus-AbsoluteLayout' 'Daedalus' );
			group: 'Tests' with: #( 'Daedalus-Tests' );
			group: 'default' with: #( 'Core' 'Tests' ).

		spec postLoadDoIt: #patchSpNullApplication ]

]

{ #category : 'actions' }
BaselineOfDaedalus >> patchSpNullApplication [ 
 
	(SpNullApplication classVarNames includes: #SkipReset) ifFalse: [
		(RBAddClassVariableRefactoring
			 variable: 'SkipReset'
			 class: SpNullApplication) execute ].
 
	(SpNullApplication class includesSelector: #skipReset:) ifFalse: [
		SpNullApplication class
			compile: 'skipReset: aBoolean
	SkipReset := aBoolean'
			classified: 'accessing' ].
 
	(SpNullApplication class includesSelector: #skipReset) ifFalse: [
		SpNullApplication class
			compile: 'skipReset
	^ SkipReset ifNil: [ false ]'
			classified: 'accessing' ].

	((SpNullApplication class sourceCodeAt: #reset ifAbsent: [ '' ])
		 includesSubstring: 'skipReset') ifFalse: [
		SpNullApplication class
			compile: 'reset
	<script>
	self skipReset ifTrue: [
		DefaultApplication := nil.
		^ self ].
	DefaultApplication ifNotNil: [ DefaultApplication reset ].
	DefaultApplication := nil'
			classified: ((SpNullApplication class includesSelector: #reset)
					 ifTrue: [ (SpNullApplication class >> #reset) protocolName ]
					 ifFalse: [ 'instance creation' ]) ]
]
