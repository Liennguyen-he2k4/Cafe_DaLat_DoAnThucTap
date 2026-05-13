import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/filter/filter_cubit.dart';

class FilterBottomSheet extends StatelessWidget {
  const FilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final filter = context.watch<FilterCubit>();
    final filterState = filter.state;

    final List<String> availableTags = [
      'view đẹp',
      'sống ảo',
      'chill',
      'sân vườn',
      'yên tĩnh',
      'decor đẹp',
      'hoàng hôn',
      'bình minh',
      'săn mây',
      'vintage',
      'hiện đại',
      'cây xanh',
      'rang xay',
      'lãng mạn',
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,           // Nền trắng
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lọc nâng cao',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 24),

          DropdownButtonFormField<double>(
            value: filterState.minRating,
            decoration: const InputDecoration(
              labelText: 'Rating tối thiểu',
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
            items: const [
              DropdownMenuItem(value: 0.0, child: Text('Tất cả')),
              DropdownMenuItem(value: 4.0, child: Text('Từ 4.0 ⭐')),
              DropdownMenuItem(value: 4.5, child: Text('Từ 4.5 ⭐')),
            ],
            onChanged: (value) => filter.setMinRating(value ?? 0.0),
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<bool?>(
            value: filterState.isOpen,
            decoration: const InputDecoration(
              labelText: 'Trạng thái',
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
            items: const [
              DropdownMenuItem(value: null, child: Text('Tất cả')),
              DropdownMenuItem(value: true, child: Text('Đang mở cửa')),
              DropdownMenuItem(value: false, child: Text('Đã đóng cửa')),
            ],
            onChanged: (value) => filter.setIsOpen(value),
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String?>(
            value: filterState.selectedTag.isEmpty ? null : filterState.selectedTag,
            decoration: const InputDecoration(
              labelText: 'Theo phong cách',
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Tất cả')),
              ...availableTags.map((tag) => DropdownMenuItem(
                value: tag,
                child: Text(tag),
              )),
            ],
            onChanged: (value) => filter.setTag(value ?? ''),
          ),

          const SizedBox(height: 32),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    filter.clear();
                    Navigator.pop(context);
                  },
                  child: const Text('Xóa lọc'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Áp dụng'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}