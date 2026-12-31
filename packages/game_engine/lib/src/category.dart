/// The type of food (or drink) a card belongs to.
enum Category {
  /// Fruit Salad, Ice Cream, Jelly, Strawberries.
  dessert,

  /// Baked Beans, Carrots, Peas, Tomatoes.
  vegetable,

  /// Fish Fingers, Lamb Chops, Sausages, Steak Pie.
  main,

  /// Baked Potato, Boiled Potatoes, Chips, Mashed Potato.
  carbohydrate,

  /// Grape Soda, Milk, Orange Soda, Water.
  drink;

  /// The value that [toJson] returns.
  ///
  /// Throws a [FormatException] if there isn't one.
  factory Category.fromJson(Object? json) =>
      values.asNameMap()[json] ??
      (throw FormatException('Unknown Category', json));

  /// This value as JSON, which is its name.
  String toJson() => name;
}
