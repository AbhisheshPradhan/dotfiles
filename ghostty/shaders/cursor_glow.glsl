// cursor_glow.glsl: soft glow around the cursor, like a CSS box-shadow.
// Uses the cursor colour from Ghostty's config (cursor-color).

const float GLOW_SIZE = 12.0;     // how far the glow spreads, in pixels
const float GLOW_STRENGTH = 0.45; // 0.0 = off, 1.0 = very bright

float sdBox(vec2 p, vec2 halfSize) {
    vec2 d = abs(p) - halfSize;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

vec3 toLinear(vec3 c) {
    return pow(c, vec3(2.2));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord.xy / iResolution.xy);

    // Cursor box in pixels: xy is its top-left corner, zw its size
    vec2 size = iCurrentCursor.zw;
    vec2 center = iCurrentCursor.xy + vec2(0.5, -0.5) * size;

    // Distance from this pixel to the cursor's edge (inside = negative)
    float d = sdBox(fragCoord - center, size * 0.5);

    // Glow only outside the cursor, fading out with distance
    float glow = step(0.0, d) * exp(-3.0 * d / GLOW_SIZE) * GLOW_STRENGTH;

    vec3 glowColor = toLinear(iCurrentCursorColor.rgb);
    fragColor.rgb = mix(fragColor.rgb, glowColor, glow);
}
