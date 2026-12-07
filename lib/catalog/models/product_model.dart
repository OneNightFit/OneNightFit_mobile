class Product {
  const Product({
    required this.id,
    required this.name,
    required this.seller,
    required this.description,
    required this.category,
    required this.size,
    required this.price,
    required this.rating,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String seller;
  final String description;
  final String category;
  final String size;
  final int price;
  final double rating;
  final String imageUrl;
}

const productCategories = <String>[
  'All',
  'Dresses',
  'Shoes',
  'Bags',
  'Accessories',
];
const productSizes = <String>[
  'S',
  'M',
  'L',
  'XL',
];

const sampleProducts = <Product>[
  Product(
    id: 'dress-01',
    name: 'Midnight Muse',
    seller: 'Luna Boutique',
    description: 'Gaun hitam elegan untuk acara malam.',
    category: 'Dresses',
    size: 'M',
    price: 285000,
    rating: 4.9,
    imageUrl: 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?auto=format&fit=crop&w=800&q=85',
  ),
  Product(
    id: 'shoes-01',
    name: 'Satin Heels',
    seller: 'Step In Style',
    description: 'Heels satin dengan desain simpel dan anggun.',
    category: 'Shoes',
    size: '38',
    price: 175000,
    rating: 4.8,
    imageUrl: 'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?auto=format&fit=crop&w=800&q=85',
  ),
  Product(
    id: 'bag-01',
    name: 'Velvet Evening Bag',
    seller: 'Chic Carry',
    description: 'Tas kecil berbahan velvet untuk melengkapi penampilan pesta.',
    category: 'Bags',
    size: 'One Size',
    price: 145000,
    rating: 4.9,
    imageUrl: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?auto=format&fit=crop&w=800&q=85',
  ),
  Product(
    id: 'accessory-01',
    name: 'Pearl Drops',
    seller: 'Little Details',
    description: 'Anting mutiara ringan dengan aksen klasik.',
    category: 'Accessories',
    size: 'One Size',
    price: 95000,
    rating: 4.7,
    imageUrl: 'https://images.unsplash.com/photo-1535632066927-ab7c9ab60908?auto=format&fit=crop&w=800&q=85',
  ),
  Product(
    id: 'dress-02',
    name: 'The Afterglow',
    seller: 'Luna Boutique',
    description: 'Gaun pesta dengan potongan modern dan warna lembut.',
    category: 'Dresses',
    size: 'L',
    price: 320000,
    rating: 5.0,
    imageUrl: 'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?auto=format&fit=crop&w=800&q=85',
  ),
  Product(
    id: 'shoes-02',
    name: 'Starlight Pumps',
    seller: 'Step In Style',
    description: 'Pumps nyaman dengan tampilan berkilau untuk acara spesial.',
    category: 'Shoes',
    size: '37',
    price: 195000,
    rating: 4.8,
    imageUrl: 'https://images.unsplash.com/photo-1560343090-f0409e92791a?auto=format&fit=crop&w=800&q=85',
  ),
];