#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Convert từ 34 tỉnh sang 63 tỉnh
Input: Tỉnh 34 + Xã 34
Output: Tỉnh 63 + Huyện 63 + Xã 63
"""

import json
from pathlib import Path


def convert_34_to_63(province_34: str, ward_34: str) -> dict:
    """
    Convert địa chỉ từ hệ 34 tỉnh sang 63 tỉnh
    
    Args:
        province_34: Tỉnh hệ 34 (vd: 'Tỉnh Vĩnh Long')
        ward_34: Xã/Phường hệ 34 (vd: 'Xã Tân Thủy')
    
    Returns:
        Dict với kết quả:
        {
            'found': True/False,
            'province_34': str,
            'ward_34': str,
            'province_63': str,
            'district_63': str,
            'ward_63': str,
            'province_code_63': int,
            'ward_code_63': float,
            'latitude': float,
            'longitude': float,
            'area_km2': float,
            'error': str (nếu không tìm thấy)
        }
    """
    base_path = Path(__file__).parent
    
    # Load data
    data_file = base_path / 'json_output' / 'convert_legacy_2025_with_location_and_default_ward.json'
    with open(data_file, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    # Tìm matching record
    for record in data:
        if (record.get('newProvince') == province_34 and 
            record.get('newWard') == ward_34):
            
            return {
                'found': True,
                'province_34': province_34,
                'ward_34': ward_34,
                'province_63': record.get('province'),
                'district_63': record.get('district'),
                'ward_63': record.get('ward'),
                'province_code_63': record.get('provinceCode'),
                'ward_code_63': record.get('wardCode'),
                'latitude': record.get('newWardLat'),
                'longitude': record.get('newWardLon'),
                'area_km2': record.get('newWardAreaKm2'),
            }
    
    return {
        'found': False,
        'province_34': province_34,
        'ward_34': ward_34,
        'error': f'Không tìm thấy: {ward_34}, {province_34}'
    }


# Example usage
if __name__ == '__main__':
    # Test case 1
    result = convert_34_to_63('Tỉnh Vĩnh Long', 'Xã Tân Thủy')
    if result['found']:
        print(f"Input (34): {result['province_34']} + {result['ward_34']}")
        print(f"Output (63): {result['province_63']} + {result['district_63']} + {result['ward_63']}")
    else:
        print(result['error'])
    
    # Test case 2
    print()
    result = convert_34_to_63('Tỉnh Cà Mau', 'Xã Hồng Dân')
    if result['found']:
        print(f"Input (34): {result['province_34']} + {result['ward_34']}")
        print(f"Output (63): {result['province_63']} + {result['district_63']} + {result['ward_63']}")
    else:
        print(result['error'])
