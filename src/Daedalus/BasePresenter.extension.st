Extension { #name : 'BasePresenter' }

{ #category : '*Daedalus' }
BasePresenter >> title [
	"A wrapped group (radio buttons, check boxes) has a title of its own; it is not the window title."

	(self mainPresenter isKindOf: AbstractSelectableGroupPresenter) ifTrue: [ ^ self mainPresenter title ].
	^ super title

]

{ #category : '*Daedalus' }
BasePresenter >> title: aString [

	(self mainPresenter isKindOf: AbstractSelectableGroupPresenter) ifTrue: [
		^ self mainPresenter title: aString ].
	^ super title: aString

]
