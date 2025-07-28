import 'package:jothidam/app/config/cache/support/data/model/support.dart';

class ContactSupportController {
  List<Support> headers = [
    // Support(
    //     title: 'Call us',
    //     subtitle: 'Talk to our executive',
    //     imagePath: 'assets/support_screen/call.png'),
    Support(
        title: 'Mail us',
        subtitle: 'Mail to our executive',
        imagePath: 'assets/support_screen/mail.png'),
  ];

  List<Support> headersTamil = [
    Support(
        title: 'எங்களை அழையுங்கள்',
        subtitle: 'எங்கள் நிர்வாகியுடன் பேசுங்கள்',
        imagePath: 'assets/support_screen/call.png'),
    Support(
        title: 'எங்களுக்கு மின்னஞ்சல் செய்க',
        subtitle: 'எங்கள் நிர்வாகிக்கு மின்னஞ்சல் செய்க',
        imagePath: 'assets/support_screen/mail.png'),
  ];

  List<Support> moreOptions = [
    Support(
        title: 'Mail US',
        subtitle: 'Mail to our executive',
        imagePath: 'assets/support_screen/mail.png'),
    Support(
        title: 'FAQs',
        subtitle: 'Discover app information',
        imagePath: 'assets/support_screen/quetion.png'),
    // Support(
    //     title: 'Feedback',
    //     subtitle: 'Tell us what you think of our app',
    //     imagePath: 'assets/support_screen/feedback.png'),
  ];
  List<Support> moreOptionsTamil = [
    Support(
        title: 'அடிக்கடி கேட்கப்படும் கேள்விகள்',
        subtitle: 'செயலியின் தகவலைக் கண்டறியவும்',
        imagePath: 'assets/support_screen/quetion.png'),
    Support(
        title: 'கருத்துக்களை வழங்கவும்',
        subtitle: 'எங்கள் செயலி பற்றிய உங்கள் கருத்துகளை எங்களிடம் சொல்லுங்கள்',
        imagePath: 'assets/support_screen/feedback.png'),
  ];
  List<Map<String, String>> faqs = [
    {
      'title': 'Lorem ipsum dolor sit amet',
      'subtitle':
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium',
    },
    {
      'title': 'Lorem ipsum dolor sit amet',
      'subtitle':
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium',
    },
    {
      'title': 'Lorem ipsum dolor sit amet',
      'subtitle':
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium',
    },
    {
      'title': 'Lorem ipsum dolor sit amet',
      'subtitle':
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium',
    },
    {
      'title': 'Lorem ipsum dolor sit amet',
      'subtitle':
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium',
    },
    {
      'title': 'Lorem ipsum dolor sit amet',
      'subtitle':
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium',
    },
  ];
}
