#!/usr/bin/env python3
import struct

def swap_endianness_4b(input_file, output_file):
    with open(input_file, 'rb') as f:
        data = f.read()
    
    file_size = len(data)
    
    if file_size % 4 != 0:
        print(f"警告: 文件大小 {file_size} 不是4的倍数，最后 {file_size % 4} 字节将不会被转换")
    
    num_4b_blocks = file_size // 4
    print(f"文件大小: {file_size} 字节")
    print(f"4字节块数量: {num_4b_blocks}")
    
    swapped_data = bytearray()
    
    for i in range(num_4b_blocks):
        offset = i * 4
        block = data[offset:offset+4]
        
        if len(block) == 4:
            swapped_block = block[::-1]
            swapped_data.extend(swapped_block)
    
    if file_size % 4 != 0:
        remaining_bytes = data[num_4b_blocks*4:]
        swapped_data.extend(remaining_bytes)
    
    with open(output_file, 'wb') as f:
        f.write(swapped_data)
    
    print(f"转换完成，输出文件: {output_file}")

if __name__ == "__main__":
    input_file = "function_new.pbd"
    output_file = "function_new_swapped.pbd"
    
    swap_endianness_4b(input_file, output_file)
