import 'package:reflectable/reflectable.dart';

/// Annotation class to enable reflection
class UtilityBillReflector extends Reflectable {
  const UtilityBillReflector()
      : super(
          invokingCapability,
          typingCapability,
          metadataCapability,
          reflectedTypeCapability,
          declarationsCapability,
        );
}

/// Use this annotation for Utility Bill classes
const utilityBillReflector = UtilityBillReflector();
