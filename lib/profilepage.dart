import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sheglam/textpage.dart';

class ProfilePage extends StatefulWidget{

  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  Future<void> _openWhatsApp() async {
    final Uri whatsappUrl = Uri.parse('https://wa.me/9647764403918'); // phone number with country code
    if (!await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication)) {
      throw 'Could not open WhatsApp';
    }
  }

  @override
  Widget build(BuildContext context){
    return ListView(
      children: [
        const ListTile(
          title: Align(
            alignment: Alignment.centerRight,
            child:
                  Text(
              "حسابي",
              style: TextStyle(fontSize: 22)//, fontWeight: FontWeight.bold),
          ),
        ),
        ),
        const Divider(),
        ListTile(
          leading: Icon(Icons.phone),
          title : Align( alignment: Alignment.centerRight, child: Text("اتصل بنا 24/7")),
          onTap:  _openWhatsApp,
        ),
        const Divider(),
        ListTile(
            leading: Icon(Icons.menu_book_rounded),
            title : Align(alignment: Alignment.centerRight,
                child: Text("كيفية الطلب من التطبيق")
            ),
            onTap: (){
              Navigator.push(context,
                MaterialPageRoute(
                    builder: (context) => const TextPage(
                    title : "كيفية الطلب من التطبيق",
                    content:
                          "تصفح المنتجات واختر المنتج المناسب واضف المنتجات الى السلة مع كتابة العنوان ورقم الهاتف ونقطة دالة والدفع يكون عن الاستلام يوجد توصيل لجميع المحافظات العراقيه بسعر 5000 دينار فقط في حال وجود اي استفسار يمكنك التواصل معنا من خلال الضغط على (اتصل بنا) في الصفحه السابقة"
                    ),
                ),
              );
            },
        )
      ],
    );
  }
}
