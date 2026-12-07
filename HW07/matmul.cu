#include "matmul.cuh"
#include <cuda.h>

// Tiled matrix multiplication: each block computes a block_dim x block_dim tile
// of C, stepping through matching tiles of A and B staged in shared memory.
// The three kernels below are identical except for the element type.

__global__ void matmul_kernel_int(const int *A, const int *B, int *C,
                                  unsigned int n) {
    // Dynamic shared memory holds both tiles: As first, then Bs
    extern __shared__ int smem_int[];
    const unsigned int bd = blockDim.x;
    int *As = smem_int;
    int *Bs = As + bd * bd;

    unsigned int tx = threadIdx.x; // column within tile
    unsigned int ty = threadIdx.y; // row within tile

    unsigned int row = blockIdx.y * bd + ty;
    unsigned int col = blockIdx.x * bd + tx;

    int sum = 0;

    unsigned int numTiles = (n + bd - 1) / bd;
    for (unsigned int t = 0; t < numTiles; ++t) {
        // Load one element of each tile; pad with zeros past the matrix edge
        unsigned int aCol = t * bd + tx;
        unsigned int bRow = t * bd + ty;
        As[ty * bd + tx] = (row < n && aCol < n) ? A[row * n + aCol] : 0;
        Bs[ty * bd + tx] = (bRow < n && col < n) ? B[bRow * n + col] : 0;
        // Make sure both tiles are fully loaded
        __syncthreads();

        for (unsigned int k = 0; k < bd; ++k)
            sum += As[ty * bd + k] * Bs[k * bd + tx];
        // Make sure everyone is done with the tiles before they are overwritten
        __syncthreads();
    }

    if (row < n && col < n)
        C[row * n + col] = sum;
}

__global__ void matmul_kernel_float(const float *A, const float *B, float *C,
                                    unsigned int n) {
    extern __shared__ float smem_float[];
    const unsigned int bd = blockDim.x;
    float *As = smem_float;
    float *Bs = As + bd * bd;

    unsigned int tx = threadIdx.x;
    unsigned int ty = threadIdx.y;

    unsigned int row = blockIdx.y * bd + ty;
    unsigned int col = blockIdx.x * bd + tx;

    float sum = 0;

    unsigned int numTiles = (n + bd - 1) / bd;
    for (unsigned int t = 0; t < numTiles; ++t) {
        unsigned int aCol = t * bd + tx;
        unsigned int bRow = t * bd + ty;
        As[ty * bd + tx] = (row < n && aCol < n) ? A[row * n + aCol] : 0.0f;
        Bs[ty * bd + tx] = (bRow < n && col < n) ? B[bRow * n + col] : 0.0f;
        __syncthreads();

        for (unsigned int k = 0; k < bd; ++k)
            sum += As[ty * bd + k] * Bs[k * bd + tx];
        __syncthreads();
    }

    if (row < n && col < n)
        C[row * n + col] = sum;
}

__global__ void matmul_kernel_double(const double *A, const double *B,
                                     double *C, unsigned int n) {
    extern __shared__ double smem_double[];
    const unsigned int bd = blockDim.x;
    double *As = smem_double;
    double *Bs = As + bd * bd;

    unsigned int tx = threadIdx.x;
    unsigned int ty = threadIdx.y;

    unsigned int row = blockIdx.y * bd + ty;
    unsigned int col = blockIdx.x * bd + tx;

    double sum = 0;

    unsigned int numTiles = (n + bd - 1) / bd;
    for (unsigned int t = 0; t < numTiles; ++t) {
        unsigned int aCol = t * bd + tx;
        unsigned int bRow = t * bd + ty;
        As[ty * bd + tx] = (row < n && aCol < n) ? A[row * n + aCol] : 0.0;
        Bs[ty * bd + tx] = (bRow < n && col < n) ? B[bRow * n + col] : 0.0;
        __syncthreads();

        for (unsigned int k = 0; k < bd; ++k)
            sum += As[ty * bd + k] * Bs[k * bd + tx];
        __syncthreads();
    }

    if (row < n && col < n)
        C[row * n + col] = sum;
}

__host__ void matmul_1(const int *A, const int *B, int *C, unsigned int n,
                       unsigned int block_dim) {
    dim3 block(block_dim, block_dim);
    unsigned int numBlocks = (n + block_dim - 1) / block_dim;
    dim3 grid(numBlocks, numBlocks);
    // Two tiles (As and Bs) of block_dim x block_dim elements each
    size_t shmem = 2 * block_dim * block_dim * sizeof(int);

    matmul_kernel_int<<<grid, block, shmem>>>(A, B, C, n);
    cudaDeviceSynchronize();
}

__host__ void matmul_2(const float *A, const float *B, float *C, unsigned int n,
                       unsigned int block_dim) {
    dim3 block(block_dim, block_dim);
    unsigned int numBlocks = (n + block_dim - 1) / block_dim;
    dim3 grid(numBlocks, numBlocks);
    size_t shmem = 2 * block_dim * block_dim * sizeof(float);

    matmul_kernel_float<<<grid, block, shmem>>>(A, B, C, n);
    cudaDeviceSynchronize();
}

__host__ void matmul_3(const double *A, const double *B, double *C,
                       unsigned int n, unsigned int block_dim) {
    dim3 block(block_dim, block_dim);
    unsigned int numBlocks = (n + block_dim - 1) / block_dim;
    dim3 grid(numBlocks, numBlocks);
    size_t shmem = 2 * block_dim * block_dim * sizeof(double);

    matmul_kernel_double<<<grid, block, shmem>>>(A, B, C, n);
    cudaDeviceSynchronize();
}
