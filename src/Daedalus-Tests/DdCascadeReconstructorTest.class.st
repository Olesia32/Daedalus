Class {
	#name : 'DdCascadeReconstructorTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'helpers' }
DdCascadeReconstructorTest >> reconstruct: aSourceString [
	^ DdCascadeReconstructor reconstructedRootSourceFor:
		  (RBParser parseMethod: aSourceString)

]

{ #category : 'tests' }
DdCascadeReconstructorTest >> testHandWrittenStyleWithFullCascadeOnReturn [
	"box := Ctor. ^ box add: a; add: b; yourself - a plausible human-written style, not decompiled."

	| text |
	text := self reconstruct:
		        'defaultLayout
		| box |
		box := SpBoxLayout newTopToBottom.
		^ box add: a; add: b; yourself'.
	self
		assert: (self treeStringFor: text) lines asArray
		equals: (DdLayoutParser new parseMethodSource:
				 'defaultLayout
				^ SpBoxLayout newTopToBottom
				add: a;
				add: b;
				yourself')
				treeString lines asArray

]

{ #category : 'tests' }
DdCascadeReconstructorTest >> testHandWrittenStyleWithoutTrailingYourselfOnReturn [
"Same style, but the author did not bother writing yourself - still detectable as a box."

	| text |
	text := self reconstruct:
		        'defaultLayout
		| box |
		box := SpBoxLayout newTopToBottom.
		^ box add: a; add: b'.
	self
		assert: (self treeStringFor: text) lines asArray
		equals: (DdLayoutParser new parseMethodSource:
				 'defaultLayout
				^ SpBoxLayout newTopToBottom
				add: a;
				add: b;
				yourself')
				treeString lines asArray

]

{ #category : 'tests' }
DdCascadeReconstructorTest >> testMixOfHandWrittenOuterAndFlattenedInnerWithMeaningfulNames [
"A plausible real style: the outer box is built and returned in one cascade, but a nested row
was pulled into its own named temp - variable names are meaningful, not tmpN."

	| text |
	text := self reconstruct:
		        'defaultLayout
		| mainBox buttonRow |
		buttonRow := SpBoxLayout newLeftToRight.
		buttonRow add: c; add: d.
		mainBox := SpBoxLayout newTopToBottom.
		^ mainBox add: a; add: (buttonRow yourself); add: b; yourself'.
	self
		assert: (self treeStringFor: text) lines asArray
		equals: (DdLayoutParser new parseMethodSource:
				 'defaultLayout
				^ SpBoxLayout newTopToBottom
				add: a;
				add: (SpBoxLayout newLeftToRight
				add: c;
				add: d;
				yourself);
				add: b;
				yourself')
				treeString lines asArray

]

{ #category : 'tests' }
DdCascadeReconstructorTest >> testOrdinaryCascadeNeedsNoReconstruction [
	self assert: (self reconstruct: 'defaultLayout
	^ SpBoxLayout newTopToBottom add: a; yourself') isNil

]

{ #category : 'tests' }
DdCascadeReconstructorTest >> testReconstructedRootSourceFor [
	"Three level nesting."

	| text |
	text := self reconstruct:
		        'defaultLayout
		| tmp1 tmp2 tmp3 |
		tmp1 := SpBoxLayout newTopToBottom.
		tmp1 add: a.
		tmp2 := SpBoxLayout newLeftToRight.
		tmp2 add: b.
		tmp3 := SpBoxLayout newTopToBottom.
		tmp3 add: c; add: d.
		tmp2 add: tmp3 yourself.
		tmp1 add: tmp2 yourself.
		^ tmp1 yourself'.
	self
		assert: (self treeStringFor: text) lines asArray
		equals: (DdLayoutParser new parseMethodSource:
				 'defaultLayout
				^ SpBoxLayout newTopToBottom
				add: a;
				add: (SpBoxLayout newLeftToRight
				add: b;
				add: (SpBoxLayout newTopToBottom
				add: c;
				add: d;
				yourself);
				yourself);
				yourself')
				treeString lines asArray

]

{ #category : 'tests' }
DdCascadeReconstructorTest >> testSingleLevelFlattenedFormWithoutTrailingYourself [

	| text |
	text := self reconstruct:
		        'defaultLayout
		| tmp1 |
		tmp1 := SpBoxLayout newTopToBottom.
		tmp1 add: a; add: b.
		^ tmp1'.
	self
		assert: (self treeStringFor: text) lines asArray
		equals: (DdLayoutParser new parseMethodSource:
				 'defaultLayout
				^ SpBoxLayout newTopToBottom
				add: a;
				add: b;
		yourself')
				treeString lines asArray

]

{ #category : 'tests' }
DdCascadeReconstructorTest >> testTemporaryThatHoldsNoLayoutStaysOpaque [
	"The temporary is inlined whatever it holds; when that is not a layout, the parser reads the
	result as an opaque node."
	self
		assert: (DdLayoutParser new parseMethodSource: 'defaultLayout
	| tmp1 |
	tmp1 := Array new: 3.
	^ tmp1') class
		equals: DdOpaqueNode

]

{ #category : 'tests' }
DdCascadeReconstructorTest >> testTwoLevelDecompiledForm [

	| text |
	text := self reconstruct:
		        'defaultLayout
		| tmp2 tmp4 |
		tmp2 := SpBoxLayout newTopToBottom.
		tmp2
		spacing: 10;
		add: a expand: false;
		add: b.
		tmp4 := SpBoxLayout newLeftToRight.
		tmp4
		add: c width: 50;
		add: d.
		tmp2 add: tmp4 yourself.
		^ tmp2 yourself'.
	self
		assert: (self treeStringFor: text) lines asArray
		equals: (DdLayoutParser new parseMethodSource:
				 'defaultLayout
				^ SpBoxLayout newTopToBottom
				spacing: 10;
				add: a expand: false;
				add: b;
				add: (SpBoxLayout newLeftToRight
				add: c width: 50;
				add: d;
				yourself);
				yourself')
				treeString lines asArray

]

{ #category : 'helpers' }
DdCascadeReconstructorTest >> treeStringFor: anExpressionSourceString [
"Builds a model tree straight from an expression's source text, without wrapping it in a
method - reconstructedRootSourceFor: answers an expression, not a full method body."

	^ (DdLayoutParser new
		   parseExpression:
		   (OCParser parseExpression: anExpressionSourceString)
		   addMessage: nil) treeString

]
