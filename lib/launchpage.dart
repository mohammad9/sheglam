import 'package:flutter/material.dart';
import 'package:sheglam/airtable_service.dart';

class LaunchPage extends StatefulWidget {
  final VoidCallback onContinue;

  const LaunchPage({required this.onContinue, super.key});

  @override
  State<LaunchPage> createState() => _LaunchPageState();
}

class _LaunchPageState extends State<LaunchPage> {
  String? imageUrl;
  String? description;

  @override
  void initState() {
    super.initState();
    _loadAirtable();

    Future.delayed(const Duration(seconds: 3600), (){
      widget.onContinue();
    });
  }

  Future<void> _loadAirtable() async {
    final service = AirtableService();
    final result = await service.fetchRecords();

    setState(() {
      imageUrl = result[result.length-1]['Image']?? null;
      description = result.reversed.map((r) => r['Name'] ?? '').join('\n');
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(0),
        decoration: BoxDecoration(
          color: Colors.grey,
          image: imageUrl != null
            ? DecorationImage(
            image: NetworkImage(imageUrl!),
            fit: BoxFit.fill
          ): null,
        ),
          child:
              Stack(
                children: [
          Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child:
                  Center(
                    child:
              ElevatedButton(onPressed: widget.onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withAlpha(255)
                  ),
                  child: const Text("تخطي")
              )
                  )
            ),
            ]
              )
          /*
          gradient: LinearGradient(
            colors: [Colors.white38, Colors.white38],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          */
        ),

        /*
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
           // const SizedBox(height: 40),
            const Text(
              "اهلا وسهلا",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontFamily: "ArialBold",
              ),
              textAlign: TextAlign.center,
            ),
            //const SizedBox(height: 5),

            if (imageUrl != null)
              Image.network(
                imageUrl!,
                height: screenHeight*0.55,
                width: screenWidth,
                fit: BoxFit.fill,
              ),

            //const SizedBox(height: 5),

            Container(
              padding: const EdgeInsets.all(4),
                child:
                Text(
                description ?? "Loading...",
                style: const TextStyle(fontSize: 24,color:  Colors.black, fontWeight: FontWeight.bold, fontFamily: "ArialBold"),
                textAlign: TextAlign.center,
                ),
            ),
            //const SizedBox(height: 5),

            ElevatedButton(
              onPressed: widget.onContinue,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                textStyle: const TextStyle(fontSize: 8),
              ),
              child: const Text("Skip"),
            ),

          ],
        ),
        */
      );
  }
}
