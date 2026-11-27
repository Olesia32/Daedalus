Class {
	#name : 'DdDragControllerTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'helpers' }
DdDragControllerTest >> resizeHost [
	"A selected widget at 100@50 - 200@90, with all eight handles."
	^ DdFakeDragHost new
		  handleRect: (100 @ 50 corner: 200 @ 90);
		  yourself

]

{ #category : 'helpers' }
DdDragControllerTest >> target [
	^ DdDropTarget new
		  containerPath: #(  );
		  index: 2;
		  indicator: (10 @ 10 corner: 60 @ 12);
		  isNoOp: false;
		  yourself

]

{ #category : 'tests - resizing' }
DdDragControllerTest >> testCanvasClickDoesNotInterruptResize [
	| controller |
	controller := DdDragController for: self resizeHost.
	[
	controller pressAt: 200 @ 90.
	controller pressedOnPath: #( 9 ).
	self assert: controller isResizing ] ensure: [ controller cancel ]

]

{ #category : 'tests' }
DdDragControllerTest >> testClickWithoutMovementIsNotADrag [
	| host controller |
	host := DdFakeDragHost new
		        target: self target;
		        yourself.
	controller := DdDragController for: host.
	controller pressAt: 5 @ 5.
	controller pressedOnPath: #( 1 ).
	controller release: 5 @ 5.
	self assert: controller state equals: #idle.
	self assert: host drops isEmpty

]

{ #category : 'tests' }
DdDragControllerTest >> testDragAndDropReportsTheTarget [

	| host controller target |
	target := self target.
	host := DdFakeDragHost new
		        target: target;
		        yourself.
	controller := DdDragController for: host.
	[
		controller pressAt: 5 @ 5.
		controller pressedOnPath: #( 1 ).
		controller moveTo: 50 @ 50.
		self assert: controller state equals: #dragging.
		self assert: controller indicatorMorph visible.
		controller release: 50 @ 50.
		self assert: controller state equals: #idle.
		self assert: controller indicatorMorph isNil.
		self assert: host drops size equals: 1.
		self assert: host drops first key equals: #( 1 ).
		self assert: host drops first value identicalTo: target ] ensure: [
		controller cancel ]

]

{ #category : 'tests - resizing' }
DdDragControllerTest >> testDragFeedbackShowsTheSnappedCells [
	| editor stub controller indicator |
	editor := self twoInARow.
	stub := DdFakeDragHost new handleRect: (0 @ 0 corner: 100 @ 40).
	stub snapper: (DdGridResizeSnapper geometry: self threeColumnGeometry node: (editor nodeAt: #( 1 ))).
	controller := DdDragController for: stub.
	[
		controller pressAt: 100 @ 40.
		self assert: controller isResizing.
		indicator := controller instVarNamed: 'indicator'.
		self assert: indicator bounds equals: (0 @ 0 corner: 100 @ 40).
		controller moveTo: 130 @ 40.
		self assert: indicator bounds equals: (0 @ 0 corner: 100 @ 40).
		self assert: indicator color equals: DdDragController resizeColor.
		controller moveTo: 170 @ 40.
		self assert: indicator bounds equals: (0 @ 0 corner: 210 @ 40).
		self assert: indicator color equals: DdDragController refusedResizeColor ]
		ensure: [ controller cancel ]

]

{ #category : 'tests - resizing' }
DdDragControllerTest >> testDraggingAHandleReportsTheNewRectangle [
	| host controller |
	host := self resizeHost.
	controller := DdDragController for: host.
	[
	controller pressAt: 200 @ 90.
	self assert: controller isResizing.
	controller moveTo: 230 @ 100.
	controller release: 230 @ 100.
	self deny: controller isResizing.
	self assert: host resizes size equals: 1.
	self assert: host resizes first first equals: #( 1 2 ).
	self assert: host resizes first second equals: #bottomRight.
	self assert: host resizes first fourth equals: (100 @ 50 corner: 230 @ 100) ]
		ensure: [ controller cancel ]

]

{ #category : 'tests' }
DdDragControllerTest >> testDropOutsideAnyContainerIsIgnored [
	| host controller |
	host := DdFakeDragHost new.
	controller := DdDragController for: host.
	[
		controller pressAt: 5 @ 5.
		controller pressedOnPath: #( 1 ).
		controller moveTo: 50 @ 50.
		self deny: controller indicatorMorph visible.
		controller release: 50 @ 50.
		self assert: host drops isEmpty ] ensure: [ controller cancel ]

]

{ #category : 'tests' }
DdDragControllerTest >> testHandleListenEvent [
	"Listener never throws."

	| controller |
	controller := DdDragController for: DdFakeDragHost new.
	controller handleListenEvent: nil

]

{ #category : 'tests' }
DdDragControllerTest >> testMoveTo [
	"Small movement does not start a drag."
	| host controller |
	host := DdFakeDragHost new
		        target: self target;
		        yourself.
	controller := DdDragController for: host.
	controller pressAt: 5 @ 5.
	controller pressedOnPath: #( 1 ).
	controller moveTo: 7 @ 7.
	self assert: controller state equals: #pressed.
	controller release: 7 @ 7.
	self assert: host drops isEmpty

]

{ #category : 'tests' }
DdDragControllerTest >> testNoOpDropIsIgnoredAndIndicatorHidden [
	| host controller |
	host := DdFakeDragHost new
		        target: (self target
				         isNoOp: true;
				         yourself);
		        yourself.
	controller := DdDragController for: host.
	[
		controller pressAt: 5 @ 5.
		controller pressedOnPath: #( 1 ).
		controller moveTo: 50 @ 50.
		self deny: controller indicatorMorph visible.
		controller release: 50 @ 50.
		self assert: host drops isEmpty ] ensure: [ controller cancel ]

]

{ #category : 'tests' }
DdDragControllerTest >> testPaletteDragReportsDescriptorAndTarget [

	| host controller target descriptor |
	target := self target.
	descriptor := Object new.
	host := DdFakeDragHost new
		        target: target;
		        paletteArea: (0 @ 0 corner: 100 @ 100);
		        descriptor: descriptor;
		        yourself.
	controller := DdDragController for: host.
	[
		controller pressAt: 10 @ 10.
		controller moveTo: 60 @ 60.
		self assert: controller state equals: #dragging.
		controller release: 60 @ 60.
		self assert: controller state equals: #idle.
		self assert: host paletteDrops size equals: 1.
		self assert: host paletteDrops first key identicalTo: descriptor.
		self assert: host paletteDrops first value identicalTo: target.
		self assert: host drops isEmpty ] ensure: [ controller cancel ]

]

{ #category : 'tests' }
DdDragControllerTest >> testPaletteDragWithoutASelectedRowIsCancelled [
	| host controller |
	host := DdFakeDragHost new
		        target: self target;
		        paletteArea: (0 @ 0 corner: 100 @ 100);
		        yourself.
	controller := DdDragController for: host.
	controller pressAt: 10 @ 10.
	controller moveTo: 60 @ 60.
	self assert: controller state equals: #idle.
	self assert: controller indicatorMorph isNil

]

{ #category : 'tests' }
DdDragControllerTest >> testPressAt [
	"Press outside the palette is no drag."
	| host controller |
	host := DdFakeDragHost new
		        target: self target;
		        paletteArea: (0 @ 0 corner: 100 @ 100);
		        descriptor: Object new;
		        yourself.
	controller := DdDragController for: host.
	controller pressAt: 200 @ 200.
	controller moveTo: 260 @ 260.
	self assert: controller state equals: #idle.
	self assert: controller indicatorMorph isNil

]

{ #category : 'tests - resizing' }
DdDragControllerTest >> testPressAwayFromHandlesDoesNotResize [
	| controller |
	controller := DdDragController for: self resizeHost.
	[
	controller pressAt: 150 @ 70.
	self deny: controller isResizing ] ensure: [ controller cancel ]

]

{ #category : 'tests' }
DdDragControllerTest >> testPressOutsideWidgetsCancelsThePendingDrag [
	| host controller |
	host := DdFakeDragHost new
		        target: self target;
		        yourself.
	controller := DdDragController for: host.
	controller pressAt: 5 @ 5.
	controller pressedOnPath: #( 1 ).
	controller pressAt: 5 @ 5.
	controller moveTo: 50 @ 50.
	self assert: controller state equals: #idle.
	self assert: controller indicatorMorph isNil

]

{ #category : 'tests - resizing' }
DdDragControllerTest >> testRelease [
	"Release without moving reports nothing."
	| host controller |
	host := self resizeHost.
	controller := DdDragController for: host.
	[
	controller pressAt: 200 @ 90.
	controller release: 200 @ 90.
	self assert: host resizes isEmpty ] ensure: [ controller cancel ]

]

{ #category : 'tests' }
DdDragControllerTest >> testUntrustworthyMapMeansNoDrag [
	| host controller |
	host := DdFakeDragHost new
		        target: self target;
		        mapAvailable: false;
		        yourself.
	controller := DdDragController for: host.
	controller pressAt: 5 @ 5.
	controller pressedOnPath: #( 1 ).
	controller moveTo: 50 @ 50.
	self assert: controller state equals: #idle.
	self assert: controller indicatorMorph isNil

]
