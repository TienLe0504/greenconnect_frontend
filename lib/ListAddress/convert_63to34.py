#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Convert từ 63 tỉnh sang 34 tỉnh
Input: Tỉnh 63 + Huyện 63 + Xã 63
Output: Tỉnh 34 + Xã 34
"""

import json
from pathlib import Path


def convert_63_to_34(province_63: str, district_63: str, ward_63: str) -> dict:
    """
    Convert địa chỉ từ hệ 63 tỉnh sang 34 tỉnh
    
    Args:
        province_63: Tỉnh hệ 63 (vd: 'Tỉnh Bến Tre')
        district_63: Huyện hệ 63 (vd: 'Huyện Ba Tri')
        ward_63: Xã/Phường hệ 63 (vd: 'Xã Tân Thủy')
    
    Returns:
        Dict với kết quả:
        {
            'found': True/False,
            'province_63': str,
            'district_63': str,
            'ward_63': str,
            'province_34': str,
            'ward_34': str,
            'province_code_34': int,
            'ward_code_34': float,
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
        if (record.get('province') == province_63 and 
            record.get('district') == district_63 and 
            record.get('ward') == ward_63):
            
            return {
                'found': True,
                'province_63': province_63,
                'district_63': district_63,
                'ward_63': ward_63,
                'province_34': record.get('newProvince'),
                'ward_34': record.get('newWard'),
                'province_code_34': record.get('newProvinceCode'),
                'ward_code_34': record.get('newWardCode'),
                'latitude': record.get('newWardLat'),
                'longitude': record.get('newWardLon'),
                'area_km2': record.get('newWardAreaKm2'),
            }
    
    return {
        'found': False,
        'province_63': province_63,
        'district_63': district_63,
        'ward_63': ward_63,
        'error': f'Không tìm thấy: {ward_63}, {district_63}, {province_63}'
    }


# Example usage
if __name__ == '__main__':
    # Test case 1
    result = convert_63_to_34('Tỉnh Bến Tre', 'Huyện Ba Tri', 'Xã Tân Thủy')
    if result['found']:
        print(f"Input (63): {result['province_63']} + {result['district_63']} + {result['ward_63']}")
        print(f"Output (34): {result['province_34']} + {result['ward_34']}")
    else:
        print(result['error'])
    
    # Test case 2
    print()
    result = convert_63_to_34('Tỉnh Bạc Liêu', 'Huyện Hồng Dân', 'Xã Lộc Ninh')
    if result['found']:
        print(f"Input (63): {result['province_63']} + {result['district_63']} + {result['ward_63']}")
        print(f"Output (34): {result['province_34']} + {result['ward_34']}")
    else:
        print(result['error'])
