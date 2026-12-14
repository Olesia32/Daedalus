"
I am the Metacello baseline of Daedalus. I load the core packages together with their dependency SpecComponentsLibrary,
and the tests in Daedalus-Tests.

Daedalus needs the current SpecComponentsLibrary. When the image already has an older one, Metacello loads it again
from the Iceberg clone the image keeps, and it never fetches that clone. So before declaring the dependency I
fast-forward such a clone to the remote master (see `#updateSpecComponentsLibraryClones`). Nothing is loaded into the
image at that step: Metacello loads the new code itself right after.

### Groups
- 'Core' — Daedalus-AbsoluteLayout and Daedalus
- 'Tests' — Daedalus-Tests
- 'default' — both

### Hierarchy
`BaselineOf`
`BaselineOfDaedalus` (this is me)

### Public API
- `BaselineOfDaedalus>>#baseline:` — declares the packages, their dependencies and the load groups
- `BaselineOfDaedalus class>>#specComponentsLibraryRepository` — where SpecComponentsLibrary is loaded from
"
Class {
	#name : 'BaselineOfDaedalus',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfDaedalus',
	#package : 'BaselineOfDaedalus'
}

{ #category : 'accessing' }
BaselineOfDaedalus class >> specComponentsLibraryRepository [

	^ 'github://Olesia32/pharo-spec-components:master/src'

]

{ #category : 'baselines' }
BaselineOfDaedalus >> baseline: spec [

	<baseline>
	spec for: #common do: [
		self updateSpecComponentsLibraryClones.

		spec
			baseline: 'SpecComponentsLibrary'
			with: [ spec repository: self class specComponentsLibraryRepository ].

		spec
			package: 'Daedalus-AbsoluteLayout';
			package: 'Daedalus'
			with: [ spec requires: #( 'SpecComponentsLibrary' 'Daedalus-AbsoluteLayout' ) ];
			package: 'Daedalus-Tests'
			with: [ spec requires: #( 'Daedalus' ) ].

		spec
			group: 'Core' with: #( 'Daedalus-AbsoluteLayout' 'Daedalus' );
			group: 'Tests' with: #( 'Daedalus-Tests' );
			group: 'default' with: #( 'Core' 'Tests' ) ]

]

{ #category : 'private' }
BaselineOfDaedalus >> isSpecComponentsLibraryClone: aRepository [

	^ aRepository name = 'pharo-spec-components' or: [
		  aRepository remotes anySatisfy: [ :remote |
			  remote url includesSubstring: 'Olesia32/pharo-spec-components' ] ]

]

{ #category : 'private' }
BaselineOfDaedalus >> updateClone: aRepository [

	[
		| remote remoteMaster localMaster |
		remote := aRepository remotes
			          detect: [ :each |
				          each url includesSubstring:
					          'Olesia32/pharo-spec-components' ]
			          ifNone: [ ^ self ].
		aRepository fetchFrom: remote.
		remoteMaster := remote
			                remoteBranchNamed: 'master'
			                ifAbsent: [ ^ self ].
		localMaster := aRepository
			               branchNamed: 'master'
			               ifAbsent: [ ^ self ].
		(localMaster commit ~= remoteMaster commit and: [
			 remoteMaster includesCommit: localMaster commit ]) ifTrue: [
			localMaster commit: remoteMaster commit ] ]
		on: Error
		do: [ :error |  ]
]

{ #category : 'private' }
BaselineOfDaedalus >> updateSpecComponentsLibraryClones [
	"Fast-forwards every Iceberg clone of SpecComponentsLibrary in the image to the remote master, so
	that Metacello, which reuses such a clone as it is, loads the current version."

	| iceRepositoryClass |
	iceRepositoryClass := Smalltalk at: #IceRepository ifAbsent: [ ^ self ].
	iceRepositoryClass registry do: [ :each |
		([ each isValid and: [ self isSpecComponentsLibraryClone: each ] ]
			 on: Error
			 do: [ false ]) ifTrue: [ self updateClone: each ] ]

]
