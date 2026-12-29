import 'package:engine/engine.dart';

/// Shared test fixtures for order item lines.

/// A valid frame snapshot used across order item tests.
const frameSnapshot = FrameSnapshot(
  brandName: 'Titan',
  modelCode: 'TT-1024',
  size: 'Medium',
  frameCategory: 'Frame',
  gender: 'Male',
  frameMaterial: 'TR90',
  frameShape: 'Square',
  frameColor: 'Blue',
  warranty: '1Y',
  mrp: 2500,
  offerPrice: 1999,
  notes: 'Gift wrap requested',
);

/// A valid lens-line draft used across order item tests.
const lensDraft = OrderItemDraft(
  productType: OrderItemType.lens,
  productId: 'l1',
  quantity: 1,
);

/// A valid frame-line draft used across order item tests.
const frameDraft = OrderItemDraft(
  productType: OrderItemType.frame,
  frame: frameSnapshot,
  quantity: 1,
);
