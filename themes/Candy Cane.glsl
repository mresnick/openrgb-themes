// Candy Cane: slanted red, white and green stripes drifting slowly, with soft snow sparkles.
// For the OpenRGB Effects plugin's Shaders effect (GLSL 1.10, Shadertoy-style).

// Things to change to taste
const float COLOUR = 9.0;   // width of each red or green stripe, in map cells
const float WHITE  = 4.0;   // width of each white stripe
const float SPEED  = 2.5;   // drift in cells a second (negative = the other way)
const float SLANT  = 0.6;   // 0 = upright stripes
const float SNOW   = 0.12;  // share of spots sparkling at any time (0 = none)

float hash(vec2 p)
{
    // Sine-free hash: GPUs evaluate sin() of large numbers imprecisely.
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec3 red   = vec3(1.00, 0.00, 0.00);
    vec3 green = vec3(0.00, 0.80, 0.05);
    vec3 white = vec3(1.00, 0.85, 0.70);  // slightly warm, so it doesn't look blue on LEDs

    // One repeat is: red, white, green, white.
    float half_ = COLOUR + WHITE;
    float x = mod(fragCoord.x + SLANT * fragCoord.y - iTime * SPEED, 2.0 * half_);
    vec3 band = x < half_ ? red : green;

    // White stripe at the end of each half, with edges softened over about a cell.
    float u = mod(x, half_);
    if (u > COLOUR + 0.5 * WHITE) band = x < half_ ? green : red;  // change colour while fully white
    float w = smoothstep(COLOUR - 0.7, COLOUR + 0.7, u) * (1.0 - smoothstep(half_ - 0.7, half_, u));
    vec3 col = mix(band, white, w);

    // Snow: now and then a small spot fades to white and back.
    vec2 cell = floor(fragCoord.xy / 2.0);
    float s = iTime / 2.5 + hash(cell);
    float pick = step(1.0 - SNOW, hash(cell + vec2(17.0, mod(floor(s), 1000.0))));
    float f = fract(s);
    float flake = pick * smoothstep(0.0, 0.35, f) * (1.0 - smoothstep(0.45, 1.0, f));
    col = mix(col, white, 0.8 * flake);

    fragColor = vec4(col, 1.0);
}
