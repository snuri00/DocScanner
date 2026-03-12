import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/image_utils.dart';

final selectedFilterProvider = StateProvider<FilterType>((ref) => FilterType.original);
