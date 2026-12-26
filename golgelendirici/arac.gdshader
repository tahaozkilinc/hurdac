shader_type spatial;
// Hurda arac govdesi: boya maskesi, pas lekeleri ve pres altinda ezilme.
// Butun parcalar arac uzayinda modellendigi icin ayni ezme ayari hepsine birden uyar.
// Kose renginin alfa degeri: 1 = oldugu gibi, 0 = arac boyasi, 0.5 = cam.

uniform vec3 boya : source_color = vec3(0.7, 0.25, 0.2);
uniform vec3 pas_rengi : source_color = vec3(0.36, 0.19, 0.11);
uniform float pas : hint_range(0.0, 1.0) = 0.45;
uniform sampler2D leke : filter_linear_mipmap, repeat_enable;
uniform float ezme : hint_range(0.0, 1.0) = 0.0;
uniform float plaka_y = 1.5;
// Aracin pres oncesi yuksekligi
uniform float ust = 1.46;
uniform vec2 sikma = vec2(1.0, 1.0);
// Restore edilen aracta 1: lekesiz, cilali boya
uniform float cila : hint_range(0.0, 1.0) = 0.0;
uniform float parlama : hint_range(0.0, 1.0) = 0.0;

varying vec3 yer;
varying vec4 kose;

float karma(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

vec3 burusma(vec3 p) {
	vec3 h = floor(p * 5.0 + 0.5);
	return vec3(karma(h), karma(h + 17.0), karma(h + 41.0)) - 0.5;
}

vec3 srgb_dogrusal(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

void vertex() {
	yer = VERTEX;
	kose = COLOR;
	if (ezme > 0.001) {
		vec3 g = burusma(VERTEX);
		float h = max(plaka_y, 0.05);
		float k = 1.0 - exp(-max(VERTEX.y, 0.0) / h * 1.5);
		float kt = 1.0 - exp(-ust / h * 1.5);
		float y2 = min(h * k / kt, h);
		VERTEX.y = mix(VERTEX.y, max(0.0, y2 - abs(g.y) * 0.16 * ezme), smoothstep(0.0, 0.12, ezme));
		VERTEX.xz += g.xz * 0.30 * ezme;
		VERTEX.xz *= sikma;
	}
}

void fragment() {
	vec3 renk = srgb_dogrusal(kose.rgb);
	float boyali = 1.0 - step(0.25, kose.a);
	float cam = step(0.25, kose.a) - step(0.75, kose.a);
	renk = mix(renk, boya * renk, boyali);
	float n = texture(leke, yer.zy * 0.42 + yer.xx * 0.23).r;
	float n2 = texture(leke, yer.xz * 1.3 + 0.37).r;
	float alt = smoothstep(0.75, 0.25, yer.y) * 0.16;
	float p = smoothstep(0.62, 0.66, n * 0.75 + n2 * 0.25 + (pas - 0.5) * 0.35 + alt);
	renk = mix(renk, pas_rengi * (0.8 + n2 * 0.5), p * boyali);
	renk *= mix(1.0, mix(0.86 + 0.24 * n2, 1.08, cila), 1.0 - cam);
	if (cam > 0.5 && ezme > 0.12) {
		discard;
	}
	if (ezme > 0.001) {
		NORMAL = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
		if (dot(NORMAL, VIEW) < 0.0) {
			NORMAL = -NORMAL;
		}
	}
	ALBEDO = renk;
	ROUGHNESS = mix(mix(mix(0.42, 0.9, p), 0.16, cila * boyali), 0.12, cam);
	SPECULAR = mix(0.5, 0.8, cam);
	EMISSION = vec3(1.0, 0.75, 0.25) * parlama * 0.45;
}
