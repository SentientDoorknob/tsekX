#ifndef TSEKF
#define TSEKF

#include "tsekI.h"
#include "tsekM.h"

void tsekF_read_file(char* filepath, char** buffer, int* out_size);

typedef struct {
	float* vertices;
	uint32_t vertices_size;
	uint32_t* indices;
	uint32_t indices_size;
	bool hasTexCoords;
} tsekFModel;

typedef struct {
	uint8_t* raw;
	uint32_t raw_size;
	uint32_t nr_channels;
	uint32_t width;
	uint32_t height;
} tsekFTexture;

void tsekF_parse_obj(char* filepath, tsekFModel* model);
void tsekF_free_model(tsekFModel* model);

void tsekF_parse_bitmap(char* filepath, tsekFTexture* texture);
void tsekF_free_texture(tsekFTexture* texture);

#endif
