#version 150

uniform sampler2D sampler0;
in vec2 texCoord0;
out vec4 fragColor;

const int R = 4; // radius of neighborhood
const int N = 4; // number of regions

void main() {
    vec2 texSize = vec2(textureSize(sampler0, 0));
    vec2 uv = texCoord0;

    float minVariance = 1e20;
    vec3 bestMean = vec3(0.0);

    for(int i = 0; i < N; i++) {
        vec3 mean = vec3(0.0);
        vec3 meanSq = vec3(0.0);
        int count = 0;

        for(int dx = -R; dx <= R; dx++) {
            for(int dy = -R; dy <= R; dy++) {
                // assign pixel to region i based on quadrant
                if((dx >= 0 && dy >= 0 && i == 0) ||
                   (dx <  0 && dy >= 0 && i == 1) ||
                   (dx <  0 && dy <  0 && i == 2) ||
                   (dx >= 0 && dy <  0 && i == 3)) {

                    vec2 offset = vec2(float(dx), float(dy)) / texSize;
                    vec3 c = texture(sampler0, uv + offset).rgb;
                    mean += c;
                    meanSq += c*c;
                    count++;
                }
            }
        }

        mean /= float(count);
        meanSq /= float(count);
        vec3 variance = meanSq - mean*mean;

        float varSum = variance.r + variance.g + variance.b;

        if(varSum < minVariance) {
            minVariance = varSum;
            bestMean = mean;
        }
    }

    fragColor = vec4(bestMean, 1.0);
}
