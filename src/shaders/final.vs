#version 330
// FighterVex final picture, corners. One triangle covers the whole screen.

layout(location = 0) in vec3 Place;

void main() {
    gl_Position = vec4(Place.xy, 0.0, 1.0);
}
