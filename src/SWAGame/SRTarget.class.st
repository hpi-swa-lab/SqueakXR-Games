"
A bullseye with ten scoring rings, 1 outermost to 10 in the centre. SRGun bullets and SRArrows report their impacts here; I mark the latest ones and show the last score.
"
Class {
	#name : #SRTarget,
	#superclass : #SRObject,
	#instVars : [
		'radius',
		'face',
		'label',
		'markers'
	],
	#category : #'SWAGame-Target',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #defaults,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget class >> boardColor [

	^ Color r: 0.76 g: 0.64 b: 0.42
]

{
	#category : #defaults,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget class >> colorForScore: anInteger [

	^ anInteger even
		ifTrue: [Color r: 0.85 g: 0.1 b: 0.1]
		ifFalse: [Color white]
]

{
	#category : #defaults,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget class >> keptHits [

	^ 10
]

{
	#category : #bow,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> arrowStuck: anArrow at: aGlobalPoint [
	"Arrows stay stuck, so they are culled with their markers."

	| arrows |
	self recordHitAt: (self globalTransform globalPointToLocal: aGlobalPoint).
	arrows := children select: [:each | each isKindOf: SRArrow].
	arrows size > self class keptHits ifTrue: [
		(arrows first: arrows size - self class keptHits) do: [:each | each remove]].
]

{
	#category : #bow,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> arrowSurface [

	^ face
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> boardSize [

	^ radius * 2 + 12cm
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> buildFace [

	| pixels source |
	pixels := 512.
	source := SRTextureSourceForm width: pixels height: pixels fill: self class boardColor.
	source editDo: [:each | each drawForm: (self faceFormOfSize: pixels) at: 0 @ 0].
	face := SRPlane new
		rotation: (Quaternion angle: 90 axis: Vector3 right);
		scale: self boardSize @ 1 @ self boardSize;
		yourself.
	face material
		shader: SRShader morphicPanel;
		texture: (SRTexture withSource: source).
	self addChild: face.
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:48'
}
SRTarget >> buildLabel [
	"Text hangs down and to the right of its origin, so the origin is its top left corner."

	label := SRTextField new
		color: Color black;
		scale: 2.8cm asVector3;
		rotation: SRTextField uprightRotation;
		position: (self boardSize / -2 + 2cm) @ (radius negated - 1.5cm) @ 2mm;
		yourself.
	self addChild: label.
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> faceFormOfSize: pixels [

	| form canvas centre ringPixels |
	form := Form extent: pixels @ pixels depth: 32.
	form fillColor: self class boardColor.
	canvas := form getCanvas.
	centre := pixels / 2.
	ringPixels := pixels * radius / self boardSize / 10.
	10 to: 1 by: -1 do: [:ring | | r |
		r := ring * ringPixels.
		canvas
			fillOval: (centre - r @ (centre - r) corner: centre + r @ (centre + r)) rounded
			color: (self class colorForScore: 11 - ring)].
	^ form
]

{
	#category : #gun,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> hitByBulletFrom: start to: end [

	| a b point |
	a := self globalTransform globalPointToLocal: start.
	b := self globalTransform globalPointToLocal: end.
	(a z * b z > 0 or: [a z = b z]) ifTrue: [^ false].
	point := a + ((b - a) * (a z / (a z - b z))).
	(self isOnBoard: point) ifFalse: [^ false].
	self recordHitAt: point.
	^ true
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> initialize [

	super initialize.
	radius := 40cm.
	markers := OrderedCollection new.
	self buildFace.
	self buildLabel.
	self updateLabel.
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> isOnBoard: aLocalPoint [

	^ aLocalPoint x abs <= (self boardSize / 2)
		and: [aLocalPoint y abs <= (self boardSize / 2)]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> label [

	^ label
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> markers [

	^ markers copy
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> radius [

	^ radius
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> recordHitAt: aLocalPoint [

	| marker |
	marker := SRSphere new
		color: Color black;
		scale: 0.8cm asVector3;
		position: aLocalPoint;
		yourself.
	self addChild: marker.
	markers addLast: marker.
	[markers size > self class keptHits] whileTrue: [markers removeFirst remove].
	self updateLabel.
	^ self scoreAt: aLocalPoint
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:45'
}
SRTarget >> scoreAt: aLocalPoint [
	"A shot on a line counts for the higher ring. Vector3 holds 32-bit floats, so the tolerance keeps a shot exactly on a line from landing just outside it."

	| distance |
	distance := (aLocalPoint x squared + aLocalPoint y squared) sqrt - 0.1mm.
	distance > radius ifTrue: [^ 0].
	^ (11 - (distance * 10 / radius) ceiling) min: 10 max: 1
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> scores [

	^ markers collect: [:each | self scoreAt: each position]
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 17:44'
}
SRTarget >> updateLabel [

	| scores |
	scores := self scores.
	label text: (scores isEmpty
		ifTrue: ['no hits']
		ifFalse: ['hit ', scores last printString, '   last ', scores size printString, ': ', (scores inject: 0 into: [:sum :each | sum + each]) printString])
]
