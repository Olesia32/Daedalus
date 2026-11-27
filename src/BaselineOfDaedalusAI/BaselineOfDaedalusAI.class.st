"
I am the Metacello baseline of the optional AI extension. I load Daedalus itself from its repository and then the
Daedalus-AI package on top of it, with its tests in Daedalus-AI-Tests.

### Groups
- 'Core' — Daedalus-AI
- 'Tests' — Daedalus-AI-Tests
- 'default' — both

### Hierarchy
`BaselineOf`
`BaselineOfDaedalusAI` (this is me)

### Public API
- `BaselineOfDaedalusAI>>#baseline:` — declares the Daedalus dependency and the Daedalus-AI package
- `BaselineOfDaedalusAI class>>#daedalusRepository` — the repository Daedalus is loaded from
"
Class {
	#name : 'BaselineOfDaedalusAI',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfDaedalusAI',
	#package : 'BaselineOfDaedalusAI'
}

{ #category : 'repository' }
BaselineOfDaedalusAI class >> daedalusRepository [
"Where BaselineOfDaedalus is - replace with the real one."

	^ 'github://OWNER/REPO:main/src'
]

{ #category : 'baselines' }
BaselineOfDaedalusAI >> baseline: spec [
	<baseline>
	spec for: #common do: [
			spec
				baseline: 'Daedalus'
				with: [ spec repository: 'github://Olesia32/Daedalus/src' ].
			spec
				package: 'Daedalus-AI'
				with: [ spec requires: #( 'Daedalus' ) ];
				package: 'Daedalus-AI-Tests'
				with: [ spec requires: #( 'Daedalus-AI' ) ].
			spec
				group: 'Core' with: #( 'Daedalus-AI' );
				group: 'Tests' with: #( 'Daedalus-AI-Tests' );
				group: 'default' with: #( 'Core' 'Tests' ) ]

]
