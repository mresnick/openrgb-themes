// Ocean: teal water with shimmering caustics, darker towards the bottom.
// For the OpenRGB Effects plugin's Shaders effect (GLSL 1.10, Shadertoy-style).

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 p = fragCoord.xy / iResolution.y;
    float t = iTime * 0.6;

    // Bend the plane with a few moving waves, then draw bright lines where
    // two sets of stripes cross zero: a web of light like sun through water.
    vec2 q = p * 3.0;
    for (int i = 0; i < 3; i++)
    {
        float k = float(i);
        q += 0.30 * vec2(sin(q.y * 1.7 + t * 0.9 + k * 1.3), cos(q.x * 1.4 - t * 0.7 + k * 2.1));
    }
    float l1 = 1.0 - abs(sin(q.x * 2.2 + t * 0.4));
    float l2 = 1.0 - abs(sin(q.y * 2.6 - t * 0.3));
    float light = pow(max(l1, l2), 10.0);

    float depth = fragCoord.y / iResolution.y;
    vec3 water = mix(vec3(0.0, 0.08, 0.28), vec3(0.0, 0.38, 0.52), depth);
    vec3 col = water + vec3(0.30, 0.90, 0.85) * light * (0.5 + 0.5 * depth);

    fragColor = vec4(min(col, vec3(1.0)), 1.0);
}
