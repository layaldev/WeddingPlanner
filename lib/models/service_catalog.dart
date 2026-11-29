enum PriceUnit { fixed, guest, serving, table }

class ServiceOption {
  const ServiceOption(
    this.name,
    this.price, {
    this.unit = PriceUnit.fixed,
    this.tableRate = 0,
    this.capacity,
    this.isNone = false,
  });

  final String name;
  final int price;
  final PriceUnit unit;
  final int tableRate;
  final int? capacity;
  final bool isNone;
}

class ServiceCategory {
  const ServiceCategory(this.name, this.options,
      {this.includedByDefault = true});

  final String name;
  final List<ServiceOption> options;
  final bool includedByDefault;
}

const _none = ServiceOption('None', 0, isNone: true);

const venueCategory = ServiceCategory('Venue', [
  ServiceOption('Wedding hall', 3500, capacity: 300),
  ServiceOption('Outdoor garden', 6500, capacity: 500),
  ServiceOption('Beach resort', 7500, capacity: 350),
  ServiceOption('Hotel ballroom', 9500, capacity: 400),
]);

const bridalBeautyCategory = ServiceCategory('Hair and makeup', [
  ServiceOption('Bridal makeup at the salon', 200),
  ServiceOption('Bridal hair and makeup at the salon', 750),
  ServiceOption('On-site bridal hair and makeup', 1100),
]);

// Approximate USD prices and hypothetical capacities for planning.
const serviceCatalog = [
  venueCategory,
  ServiceCategory('Catering', [
    ServiceOption('Traditional Lebanese buffet', 35, unit: PriceUnit.guest),
    ServiceOption('International buffet', 50, unit: PriceUnit.guest),
    ServiceOption('Premium mixed buffet', 75, unit: PriceUnit.guest),
  ]),
  ServiceCategory(
      'Drinks',
      [
        ServiceOption('Soft drinks and juices', 8, unit: PriceUnit.guest),
        ServiceOption('Open bar', 20, unit: PriceUnit.guest),
        _none,
      ],
      includedByDefault: false),
  ServiceCategory('Wedding cake', [
    ServiceOption('Traditional', 3, unit: PriceUnit.serving),
    ServiceOption('Customized', 5, unit: PriceUnit.serving),
    ServiceOption('Luxury multi-tier', 8, unit: PriceUnit.serving),
  ]),
  ServiceCategory('Decorations', [
    ServiceOption('Basic', 300, unit: PriceUnit.table, tableRate: 50),
    ServiceOption('Floral', 800, unit: PriceUnit.table, tableRate: 95),
    ServiceOption('Luxury floral', 1500, unit: PriceUnit.table, tableRate: 150),
  ]),
  ServiceCategory('Photography and videography', [
    ServiceOption('Photos only', 1000),
    ServiceOption('Photo and video', 1800),
    ServiceOption('Full package with drone', 2200),
  ]),
  ServiceCategory(
      'Entertainment',
      [
        ServiceOption('DJ', 1000),
        ServiceOption('Live band', 1600),
        ServiceOption('DJ and band', 3500),
        _none,
      ],
      includedByDefault: false),
  ServiceCategory(
      'Zaffe',
      [
        ServiceOption('Traditional drummers and dabke dancers', 600),
        ServiceOption('Full zaffe troupe', 1200),
        _none,
      ],
      includedByDefault: false),
  ServiceCategory('Wedding dress', [
    ServiceOption('Rental', 900),
    ServiceOption('Ready-made purchase', 1500),
    ServiceOption('Custom-made', 3500),
  ]),
  ServiceCategory("Groom's suit", [
    ServiceOption('Rental', 150),
    ServiceOption('Ready-made', 350),
    ServiceOption('Tailored', 900),
  ]),
  ServiceCategory(
      'Wedding favors',
      [
        ServiceOption('Chocolates', 2, unit: PriceUnit.guest),
        ServiceOption('Personalized souvenirs', 4, unit: PriceUnit.guest),
        _none,
      ],
      includedByDefault: false),
  bridalBeautyCategory,
];
