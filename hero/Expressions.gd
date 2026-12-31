extends RefCounted

# A suffix of Both expands to the actor's left and right.
const POSES = {
	"Neutral": {},
	"Artificial politeness": {"mouthSmileBoth":.64,"browInnerUp":.43,"eyeWideBoth":.18},
	"Passive-aggressive smile": {"mouthSmileLeft":.64,"mouthPressBoth":.32,"browOuterUpRight":.7,"cheekSquintLeft":.32},
	"Excuse me?": {"browOuterUpLeft":1.,"browInnerUp":.47,"eyeWideBoth":.37,"jawOpen":.22,"mouthFrownRight":.26},
	"Suspicious squint": {"eyeSquintBoth":.53,"browDownRight":.67,"mouthLeft":.21},
	"Absolute disbelief": {"browInnerUp":.92,"browOuterUpBoth":.82,"eyeWideBoth":.72,"jawOpen":.37},
	"Condescending smirk": {"mouthSmileRight":.77,"mouthDimpleRight":.52,"eyeSquintLeft":.3,"browOuterUpLeft":.64},
	"Suppressed anger": {"browDownBoth":.82,"mouthPressBoth":.64,"nostrilBoth":.43,"chinTension":.44},
	"Manager demand": {"browDownBoth":.81,"browOuterUpLeft":.48,"jawOpen":.28,"noseSneerRight":.43,"mouthStretchBoth":.33},
	"Extreme outrage": {"browDownBoth":1.,"noseSneerBoth":.62,"eyeWideBoth":.42,"mouthStretchBoth":.46,"jawOpen":.64},
	"Smug satisfaction": {"mouthSmileLeft":.62,"mouthSmileRight":.34,"eyeSquintBoth":.28,"cheekSquintBoth":.34},
	"Fake innocence": {"browInnerUp":.82,"eyeWideBoth":.58,"mouthPucker":.22},
	"Embarrassed realization": {"eyeLookInLeft":.48,"eyeLookOutRight":.48,"eyeLookDownBoth":.39,"mouthRollLower":.6,"browInnerUp":.55},
	"Disgust": {"noseSneerBoth":.78,"noseWrinkle":.51,"mouthUpperUpLeft":.4,"eyeSquintBoth":.36},
	"Dramatic eye roll": {"eyeLookUpBoth":.93,"mouthRight":.26,"mouthPressBoth":.4,"browOuterUpRight":.63},
	"Forced apology": {"mouthPucker":.14,"browInnerUp":.71,"mouthFrownBoth":.4,"eyeLookDownBoth":.43},
	"Judgmental stare": {"browDownRight":.51,"browOuterUpLeft":.7,"eyeSquintRight":.29,"mouthPressBoth":.24},
	"Silent disappointment": {"mouthFrownBoth":.53,"eyeLookDownBoth":.57,"browInnerUp":.34,"chinTension":.31},
	"Victorious smile": {"mouthSmileBoth":.94,"cheekSquintBoth":.62,"eyeSquintBoth":.22,"jawOpen":.19},
	"Complete emotional meltdown": {"jawOpen":.86,"mouthStretchBoth":.4,"browDownBoth":.85,"eyeWideBoth":.37,"neckTension":.51,"noseSneerLeft":.51}
}
