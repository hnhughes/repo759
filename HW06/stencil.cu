#include "stencil.cuh"
#include <cuda.h>

// Computes the convolution of image and mask, storing the result in output.
// Each thread should compute _one_ element of the output matrix.
// Shared memory should be allocated _dynamically_ only.
//
// image is an array of length n.
// mask is an array of length (2 * R + 1).
// output is an array of length n.
// All of them are in device memory
//
// Assumptions:
// - 1D configuration
// - blockDim.x >= 2 * R + 1
//
// The following should be stored/computed in shared memory:
// - The entire mask
// - The elements of image that are needed to compute the elements of output corresponding to the threads in the given block
// - The output image elements corresponding to the given block before it is written back to global memory
__global__ void stencil_kernel(const float* image, const float* mask, float* output, unsigned int n, unsigned int R){
    
    //Declaring shared memory
    extern __shared__ float sdata[];
    unsigned int tid = threadIdx.x;
    unsigned int i = blockIdx.x * blockDim.x + threadIdx.x;
    float* masks = sdata;               //Points to the mask in shared memory
    float* images = masks + (2 * R + 1); //Points to the image in shared memory
    float* outputs = images + (blockDim.x + 2 * R); //Points to the output passed all the images

    //Copy the mask from global memory into shared memory
    if (tid < 2 * R + 1) masks[tid] = mask[tid];

    //Loading the image values into shared memory
    //k = slot in the shared tile; each thread starts at tid and jumps by blockDim.x until the tile (blockDim.x + 2R) is full
    for (unsigned int k = tid; k < blockDim.x + 2 * R; k += blockDim.x) {
        int g = (int)(blockIdx.x * blockDim.x + k) - (int)R;   //global index for images[k]: block start + k, shifted left R for the edge
        images[k] = (g >= 0 && g < (int)n) ? image[g] : 1.0f; //copy image[g] if it's inside the array, else use 1.0f
    }

    __syncthreads();
    
    float sum = 0.0f;
    for (int j = -(int)R; j <= (int)R; j++){
        sum += images[tid + R + j] * masks[j + R];
    }
    outputs[tid] = sum;

    if (i < n) output[i] = outputs[tid];
}


// Makes one call to stencil_kernel with threads_per_block threads per block.
// You can consider following the kernel call with cudaDeviceSynchronize (but if you use
// cudaEventSynchronize to time it, that call serves the same purpose as cudaDeviceSynchronize).
//
// Assumptions:
// - threads_per_block >= 2 * R + 1
__host__ void stencil(const float* image, const float* mask, float* output, unsigned int n, unsigned int R, unsigned int threads_per_block){
    size_t mems_size = ((2 * R + 1) + (threads_per_block + 2 * R) + threads_per_block) * sizeof(float);
    unsigned int num_blocks = (n + threads_per_block -1) / threads_per_block;

    stencil_kernel<<<num_blocks, threads_per_block, mems_size>>>(image, mask, output, n, R);
    cudaDeviceSynchronize();
}