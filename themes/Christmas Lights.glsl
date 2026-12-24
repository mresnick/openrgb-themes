// Christmas Lights: strings of coloured bulbs with a gentle twinkle.
// For the OpenRGB Effects plugin's Shaders effect (GLSL 1.10, Shadertoy-style).

// Things to change to taste
const float BULB    = 3.0;   // bulb spacing in map cells (bigger = fewer, larger bulbs)
const float TWINKLE = 0.30;  // share of bulbs that twinkle in each 4-second slot (0 = steady)
const float GAP     = 0.25;  // brightness between bulbs (0 = dark gaps)

float hash(vec2 p)
{
    // Sine-free hash: GPUs evaluate sin() of large numbers imprecisely.
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

vec3 bulbColour(float i)
{
    if (i < 0.5) return vec3(1.00, 0.00, 0.00);  // red
    if (i < 1.5) return vec3(0.00, 0.85, 0.05);  // green
    if (i < 2.5) return vec3(1.00, 0.45, 0.00);  // gold
    if (i < 3.5) return vec3(0.00, 0.10, 1.00);  // blue
    return vec3(1.00, 0.70, 0.35);               // warm white
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    // Rows of bulbs; every other row is shifted half a bulb, like strings wound round a tree.
    vec2 p = fragCoord.xy / BULB;
    float row = floor(p.y);
    p.x += 0.5 * mod(row, 2.0);
    vec2 cell = vec2(floor(p.x), row);
    vec2 d = fract(p) - 0.5;

    // Fixed colour order along each string; the step of 2 per row keeps neighbours different.
    vec3 col = bulbColour(floor(mod(cell.x + 2.0 * cell.y, 5.0)));

    // Round glow, dimmer between bulbs.
    float glow = mix(GAP, 1.0, 1.0 - smoothstep(0.15, 0.65, length(d)));

    // Slow breathing, each bulb with its own phase.
    float h = hash(cell);
    float level = 0.85 + 0.15 * sin(iTime * (0.6 + 0.6 * h) + h * 6.2832);

    // Now and then a bulb fades down and back up.
    float s = iTime / 4.0 + h;
    float pick = step(1.0 - TWINKLE, hash(cell + vec2(17.0, mod(floor(s), 1000.0))));
    float f = fract(s);
    float dip = smoothstep(0.0, 0.3, f) * (1.0 - smoothstep(0.5, 0.9, f));
    level *= 1.0 - 0.85 * pick * dip;

    fragColor = vec4(col * glow * level, 1.0);
}
