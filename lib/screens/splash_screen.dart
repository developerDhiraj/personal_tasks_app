import 'package:flutter/material.dart';
import 'package:personal_task/screens/home_screen.dart';

import '../services/local_db.dart';



class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();

}

class _SplashScreenState extends State<SplashScreen> {
  final TextEditingController _nameController = TextEditingController();

  Future<void> _loadUserData() async {
    final data = await TaskDatabase.instance.getUserData();

    if (data != null){
      setState(() {
        _nameController.text = data['name'] ??"Demo";
      });
      
      print("Load User Data : ${_nameController.text}");
    } else {
      _nameController.text = "Demo";
    }
  }

  Future <void> _saveUserName() async {
    await TaskDatabase.instance.saveUserData(
      _nameController.text
    );
  }
  



  @override
  void initState() {
    super.initState();
    _loadUserData();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Opacity(opacity: 0.25,
          child: Image.asset(
              'assets/images/grocery_bg.jpg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Center(
                child:Padding(
                  padding: EdgeInsets.symmetric(vertical: 100),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/demo_user.jpg',
                        fit: BoxFit.cover,
                        width: 280,
                        height: 170,
                      ),
                      SizedBox(height: 15,),
                      Text("Welcome back!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),),
                      SizedBox(height: 15,),
                      Container(
                        width: 300,
                        decoration: BoxDecoration(
                          borderRadius:BorderRadius.circular(25),
                          color: Color(0xFFD9D9D9)
                        ),
                        child: TextField(
                          controller: _nameController,
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "Enter Name",
                              hintStyle: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18
                              ),
                              suffixIcon: Icon(Icons.edit)
                          ),
                          onChanged: (value) => _saveUserName(),
                        ),
                      ),
                      SizedBox(height: 45,),
                      Text("Your personal task manager.", style: TextStyle(fontSize: 25, color: Colors.black)),
                      SizedBox(height: 65,),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xff81DC73),
                          minimumSize: Size(300,50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)
                          )
                        ),
                          onPressed: (){
                            Navigator.push(context, MaterialPageRoute(builder: (context)=>HomeScreen()));
                          },
                          child: Text("Continue"))
                    ],
                  ),
                )
              
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
