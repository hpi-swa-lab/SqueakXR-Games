Class {
	#name : #SRTargetTest,
	#superclass : #TestCase,
	#instVars : [
		'scene',
		'target'
	],
	#category : #'SWAGame-Tests'
}

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> setUp [

	super setUp.
	scene := SRObject new.
	target := SRTarget new.
	scene addChild: target.
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> shootThrough: aLocalPoint [
	"A bullet path crossing the board at aLocalPoint, coming from 1m in front."

	^ target
		hitByBulletFrom: (target globalTransform localPointToGlobal: aLocalPoint + (0 @ 0 @ 1m))
		to: (target globalTransform localPointToGlobal: aLocalPoint - (0 @ 0 @ 1m))
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> testABulletBesideTheBoardFliesOn [

	self deny: (self shootThrough: 47cm @ 0 @ 0).
	self assert: target markers isEmpty
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> testABulletEndingShortOfTheBoardDoesNotHit [

	self deny: (target
		hitByBulletFrom: 0 @ 0 @ 1m
		to: 0 @ 0 @ 1cm).
	self assert: target markers isEmpty
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> testABulletIsMarkedWhereItCrossesTheBoard [

	| expected |
	target
		globalTranslation: 1m @ 2m @ -5m;
		globalRotation: (Quaternion angle: 30 axis: Vector3 up).
	expected := target globalTransform localPointToGlobal: 10cm @ -5cm @ 0.
	self assert: (target
		hitByBulletFrom: expected + (0.3 @ 0.1 @ 2)
		to: expected - (0.3 @ 0.1 @ 2)).
	self assert: 1 equals: target markers size.
	self assert: (target markers first globalTranslation - expected) length < 1mm.
	self assert: #(8) equals: target scores asArray
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> testAShotOnALineScoresTheHigherRing [

	self assert: 10 equals: (target scoreAt: 4cm @ 0 @ 0).
	self assert: 9 equals: (target scoreAt: 4.1cm @ 0 @ 0).
	self assert: 2 equals: (target scoreAt: 0 @ 36cm @ 0).
	self assert: 1 equals: (target scoreAt: 40cm @ 0 @ 0)
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> testAnArrowSticksIntoTheTargetAndIsMarkedAtItsImpact [

	| arrow impact |
	target globalTranslation: 0 @ 2m @ -3m.
	arrow := SRArrow new.
	scene addChild: arrow.
	arrow globalTranslation: 5cm @ 2m @ 0.
	arrow launchWith: 0 @ 0 @ -20.
	5 timesRepeat: [arrow isStepping ifTrue: [arrow step: 0.1]].
	self assert: arrow parent == target.
	self assert: arrow isStuck.
	impact := arrow tip - (arrow forward * SRArrow penetrationDepth).
	self assert: 1 equals: target markers size.
	self assert: (target markers first globalTranslation - impact) length < 1mm.
	self assert: (target scoreAt: target markers first position) = (target scores first)
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> testEachRingScoresItsValue [

	1 to: 10 do: [:ring | | distance |
		distance := ring - 0.5 * 4cm.
		self assert: 11 - ring equals: (target scoreAt: (distance / 2 sqrt) @ (distance / 2 sqrt) @ 0).
		self assert: 11 - ring equals: (target scoreAt: 0 @ distance negated @ 0)]
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> testOnlyTheLatestTenArrowsStayStuck [

	| arrows |
	target globalTranslation: 0 @ 2m @ -3m.
	arrows := (1 to: 12) collect: [:i | | arrow |
		arrow := SRArrow new.
		scene addChild: arrow.
		arrow globalTranslation: i * 2cm @ 2m @ 0.
		arrow launchWith: 0 @ 0 @ -20.
		5 timesRepeat: [arrow isStepping ifTrue: [arrow step: 0.1]].
		arrow].
	self assert: 10 equals: (target children count: [:each | each isKindOf: SRArrow]).
	self assert: 10 equals: target markers size.
	self deny: ((arrows first: 2) anySatisfy: [:each | each parent == target])
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> testOnlyTheLatestTenHitsAreMarked [

	| first |
	1 to: 12 do: [:i | self shootThrough: i * 3cm @ 0 @ 0].
	first := target markers first.
	self assert: 10 equals: target markers size.
	self assert: (first position x - 9cm) abs < 1mm.
	self assert: 10 equals: (target children count: [:each | each isKindOf: SRSphere])
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> testOutsideTheFaceScoresZero [

	self assert: 0 equals: (target scoreAt: 40.1cm @ 0 @ 0).
	self assert: 0 equals: (target scoreAt: 30cm @ 30cm @ 0)
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> testTheCentreScoresTen [

	self assert: 10 equals: (target scoreAt: 0 @ 0 @ 0)
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> testTheCornerOfTheBoardHitsButScoresZero [

	self assert: (self shootThrough: 45cm @ 45cm @ 0).
	self assert: #(0) equals: target scores asArray
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTargetTest >> testTheLabelShowsTheLatestScoreAndTheSum [

	self assert: 'no hits' equals: target label text.
	self shootThrough: 0 @ 0 @ 0.
	self shootThrough: 39cm @ 0 @ 0.
	self assert: 'hit 1   last 2: 11' equals: target label text
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:48'
}
SRTargetTest >> testTheLongestLabelFitsBelowTheFace [

	| label half left top bottom right |
	label := target label.
	label text: 'hit 10   last 10: 100'.
	half := target boardSize / 2.
	left := label position x.
	top := label position y.
	bottom := top - (label textHeight * label scale y).
	right := left + (label textWidth * label scale x).
	self assert: top <= (target radius negated - 1cm).
	self assert: bottom >= (half negated + 1cm).
	self assert: left >= (half negated + 1cm).
	self assert: right <= (half - 1cm)
]
