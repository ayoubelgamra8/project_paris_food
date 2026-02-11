// Menu data for Paris Food Restaurant
// Based on the official menu card

class MenuData {
  static const List<Map<String, dynamic>> pizzaItems = [
    {'name': 'MARGHERITA', 'price': 30, 'station': 'grill'},
    {'name': 'CHAMPIGNON', 'price': 35, 'station': 'grill'},
    {'name': 'CHARCUTERIE', 'price': 40, 'station': 'grill'},
    {'name': 'POULET', 'price': 40, 'station': 'grill'},
    {'name': 'THON', 'price': 40, 'station': 'grill'},
    {'name': 'VIANDE HACHEE', 'price': 40, 'station': 'grill'},
    {'name': '4 FROMAGE', 'price': 50, 'station': 'grill'},
    {'name': '4 SAISON', 'price': 50, 'station': 'grill'},
    {'name': 'FRUITS DE MER', 'price': 50, 'station': 'grill'},
    {'name': 'ROYAL', 'price': 50, 'station': 'grill'},
    {'name': 'PARIS FOOD', 'price': 60, 'station': 'grill'},
    {'name': 'CHOCOLAT', 'price': 60, 'station': 'grill'},
  ];

  static const List<Map<String, dynamic>> tacosItems = [
    {'name': 'POULET', 'price': 25, 'station': 'grill'},
    {'name': 'VIANDE HACHEE', 'price': 25, 'station': 'grill'},
    {'name': 'VIANDE HACHEE', 'price': 30, 'station': 'grill'},
    {'name': 'MIXTE', 'price': 30, 'station': 'grill'},
    {'name': 'NUGGET', 'price': 30, 'station': 'grill'},
    {'name': 'CRISPY', 'price': 30, 'station': 'grill'},
    {'name': 'CORDON BLEU', 'price': 30, 'station': 'grill'},
    {'name': 'ROYAL', 'price': 30, 'station': 'grill'},
    {'name': 'PASTIGOS', 'price': 40, 'station': 'grill'},
    {'name': 'GRATINE + NORMAL + 5DH', 'price': 0, 'station': 'grill'},
    {'name': 'GRATINE PIZZA + NORMAL +10DH', 'price': 0, 'station': 'grill'},
  ];

  static const List<Map<String, dynamic>> burgerItems = [
    {'name': 'CHEESE BURGER', 'price': 25, 'station': 'grill'},
    {'name': 'CHICKEN BURGER', 'price': 25, 'station': 'grill'},
    {'name': 'KING BURGER', 'price': 35, 'station': 'grill'},
    {'name': 'DOUBLE CHICKEN', 'price': 35, 'station': 'grill'},
    {'name': 'BURGER AMERICAIN', 'price': 40, 'station': 'grill'},
  ];

  static const List<Map<String, dynamic>> pasticcioItems = [
    {'name': 'CHARCUTERIE', 'price': 40, 'station': 'grill'},
    {'name': 'POULET', 'price': 40, 'station': 'grill'},
    {'name': 'SAUCISSE', 'price': 40, 'station': 'grill'},
    {'name': 'VIANDE HACHEE', 'price': 40, 'station': 'grill'},
    {'name': 'MIXTE', 'price': 40, 'station': 'grill'},
    {'name': 'FRUIT DE MER', 'price': 50, 'station': 'grill'},
    {'name': 'PASTICCIO FAMILY', 'price': 120, 'station': 'grill'},
  ];

  static const List<Map<String, dynamic>> platsItems = [
    {'name': 'POULET', 'price': 45, 'station': 'grill'},
    {'name': 'VIANDE HACHEE', 'price': 45, 'station': 'grill'},
    {'name': 'PLAT MIXTE', 'price': 45, 'station': 'grill'},
    {'name': 'ESCALOPE POULET', 'price': 45, 'station': 'grill'},
    {'name': 'CORDON BLEU', 'price': 45, 'station': 'grill'},
    {'name': 'PLATS ESCALOPE', 'price': 50, 'station': 'grill'},
  ];

  static const List<Map<String, dynamic>> sandwichItems = [
    {'name': 'OMELETTE FROMAGE', 'price': 15, 'station': 'grill'},
    {'name': 'THON', 'price': 15, 'station': 'grill'},
    {'name': 'VIANDE HACHEE', 'price': 20, 'station': 'grill'},
    {'name': 'MIXTE', 'price': 20, 'station': 'grill'},
    {'name': 'KEBAB', 'price': 25, 'station': 'grill'},
    {'name': 'NUGGET', 'price': 25, 'station': 'grill'},
    {'name': 'CRISPY', 'price': 25, 'station': 'grill'},
    {'name': 'CORDON BLEU', 'price': 25, 'station': 'grill'},
  ];

  static const List<Map<String, dynamic>> paniniItems = [
    {'name': 'PANINI', 'price': 15, 'station': 'grill'},
  ];

  static const List<Map<String, dynamic>> patsItems = [
    {'name': 'BECARBONARA', 'price': 30, 'station': 'grill'},
    {'name': 'POULET', 'price': 30, 'station': 'grill'},
    {'name': 'BOLONAISE', 'price': 30, 'station': 'grill'},
    {'name': 'FRUIT DE MER', 'price': 35, 'station': 'grill'},
  ];

  static const List<Map<String, dynamic>> supplementItems = [
    {'name': 'NUGGET 5 PIECES', 'price': 20, 'station': 'grill'},
    {'name': 'FRITE', 'price': 10, 'station': 'grill'},
    {'name': 'FROMAGE', 'price': 5, 'station': 'grill'},
  ];

  static const List<Map<String, dynamic>> petitDejeunerItems = [
    {'name': 'THE', 'price': 8, 'station': 'drinks'},
    {'name': 'CAFE', 'price': 6, 'station': 'drinks'},
    {'name': 'JUS AU CHOIX', 'price': 10, 'station': 'drinks'},
    {'name': 'LAIT AU CHOCOLAT', 'price': 6, 'station': 'drinks'},
    {'name': 'OMELLETTE AU MILLE', 'price': 15, 'station': 'grill'},
    {'name': 'OMELLETTE AU FROMAGE', 'price': 15, 'station': 'grill'},
    {'name': 'OMELLETTE AUX CREVETTES', 'price': 15, 'station': 'grill'},
    {'name': 'OMELLETTE NATURE', 'price': 10, 'station': 'grill'},
    {'name': 'OMELLETTE AUX CHAMPIGNONS', 'price': 8, 'station': 'grill'},
    {
      'name': 'CREPE AUX FRUITS ET CHOCOLAT 3P',
      'price': 15,
      'station': 'dessert',
    },
    {'name': 'GAUFRES', 'price': 15, 'station': 'dessert'},
    {'name': 'PANNA COTTA', 'price': 15, 'station': 'dessert'},
    {'name': 'CREME CARAMEL', 'price': 15, 'station': 'dessert'},
    {'name': 'TIRAMISU', 'price': 15, 'station': 'dessert'},
    {'name': 'MSEMMEN', 'price': 10, 'station': 'grill'},
    {'name': 'MAKROUT', 'price': 9, 'station': 'dessert'},
  ];

  static const List<Map<String, dynamic>> boissonsItems = [
    {'name': 'JUS D\'ORANGE', 'price': 15, 'station': 'drinks'},
    {'name': 'JUS DE BANANE', 'price': 15, 'station': 'drinks'},
    {'name': 'JUS D\'AVOCAT', 'price': 25, 'station': 'drinks'},
    {'name': 'JUS MOKHITO', 'price': 20, 'station': 'drinks'},
    {'name': 'JUS PANACHE', 'price': 20, 'station': 'drinks'},
    {'name': 'JUS ZAZZAJ', 'price': 30, 'station': 'drinks'},
    {'name': 'CANETTES', 'price': 8, 'station': 'drinks'},
  ];

  static const List<Map<String, dynamic>> saladesItems = [
    {'name': 'SALADE PECHEUR', 'price': 30, 'station': 'grill'},
    {'name': 'SALADE MEXICAINE', 'price': 30, 'station': 'grill'},
    {'name': 'SALADE MAROCAINE', 'price': 20, 'station': 'grill'},
    {'name': 'SALADE VARIEE', 'price': 25, 'station': 'grill'},
  ];

  static const List<Map<String, dynamic>> dessertsItems = [
    {'name': 'CREPE', 'price': 25, 'station': 'dessert'},
    {'name': 'PANNA COTTA', 'price': 25, 'station': 'dessert'},
    {'name': 'CREME CARAMEL', 'price': 25, 'station': 'dessert'},
    {'name': 'TIRAMISU', 'price': 40, 'station': 'dessert'},
    {'name': 'SALADE DE FRUITS', 'price': 40, 'station': 'dessert'},
  ];

  // Helper method to get items by category
  static List<Map<String, dynamic>> getItemsByCategory(String category) {
    switch (category.toUpperCase()) {
      case 'PIZZA':
        return pizzaItems;
      case 'TACOS':
        return tacosItems;
      case 'BURGER':
        return burgerItems;
      case 'PASTICCIO':
        return pasticcioItems;
      case 'PLATS':
        return platsItems;
      case 'SANDWICH':
        return sandwichItems;
      case 'PANINI':
        return paniniItems;
      case 'PATS':
        return patsItems;
      case 'SUPPLEMENT':
        return supplementItems;
      case 'PETIT DEJEUNER':
        return petitDejeunerItems;
      case 'BOISSONS':
        return boissonsItems;
      case 'SALADES':
        return saladesItems;
      case 'DESSERTS':
        return dessertsItems;
      default:
        return [];
    }
  }
}
