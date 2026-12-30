import 'package:flutter_test/flutter_test.dart';
import 'package:login/calculator.dart';

void main(){
  //GIVEN //WHEN //THEN

  group("Calculator test",(){
    test("Give two numbers WHEN adding, THEN return sum",(){
      final calculator=Calculator();
      int result = calculator.add(10,5);
      expect(result,15);
    });
  });
}
