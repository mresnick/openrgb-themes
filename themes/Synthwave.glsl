// Synthwave: a striped sunset over a scrolling neon grid.
// For the OpenRGB Effects plugin's Shaders effect (GLSL 1.10, Shadertoy-style).

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 p = fragCoord.xy / iResolution.xy;
    float aspect = iResolution.x / iResolution.y;
    float horizon = 0.42;
    vec3 col;

    if (p.y > horizon)
    {
        // Sky: violet overhead fading to hot pink at the horizon.
        float h = (p.y - horizon) / (1.0 - horizon);
        col = mix(vec3(1.0, 0.15, 0.55), vec3(0.20, 0.0, 0.45), pow(h, 0.6));

        // Sun with the classic horizontal cut-outs.
        vec2 s = vec2((p.x - 0.5) * aspect, p.y - horizon - 0.05);
        float r = length(s);
        float stripes = step(0.5, fract(p.y * 18.0 - iTime * 0.3)) + step(0.25, h);
        float sun = smoothstep(0.36, 0.33, r) * min(stripes, 1.0);
        vec3 sunCol = mix(vec3(1.0, 0.25, 0.35), vec3(1.0, 0.85, 0.15), clamp(h * 2.0, 0.0, 1.0));
        col = mix(col, sunCol, sun);
    }
    else
    {
        // Ground: perspective grid scrolling towards you.
        float d = (horizon - p.y) / horizon;          // 0 at horizon, 1 at bottom
        float z = 1.0 / (d + 0.08);                     // depth
        float gx = (p.x - 0.5) * aspect * z * 1.2;
        float gz = z + iTime * 1.6;
        float lx = abs(fract(gx) - 0.5);
        float lz = abs(fract(gz) - 0.5);
        float width = 0.06 + 0.10 * d;
        float line = max(smoothstep(width, 0.0, 0.5 - lx), smoothstep(width, 0.0, 0.5 - lz));
        vec3 ground = vec3(0.06, 0.0, 0.12);
        vec3 neon = mix(vec3(1.0, 0.2, 0.8), vec3(0.0, 0.9, 1.0), d);
        col = mix(ground, neon, line * (0.35 + 0.65 * d));
        // Glow along the horizon.
        col += vec3(1.0, 0.2, 0.6) * smoothstep(0.12, 0.0, d) * 0.6;
    }

    fragColor = vec4(min(col, vec3(1.0)), 1.0);
}
