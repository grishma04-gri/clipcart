import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:login/model/user_model.dart';
import 'package:login/repository/user_repo.dart';

class UserRepoImpl implements UserRepo{
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  UserRepoImpl({FirebaseAuth? firebaseAuth, FirebaseFirestore? db})
    : auth = firebaseAuth ?? FirebaseAuth.instance,
      firestore = db ?? FirebaseFirestore.instance;

  @override
  Future<void> addUser(String id, UserModel model) async{
    return await firestore
        .collection("user")
        .doc(id)
        .set(model.toMap());
  }

  @override
  Future<void> deleteUser(String id) async{
    return await firestore
        .collection("user")
        .doc(id).delete();
  }

  @override
  Future<void> editProfile(String id, UserModel model) async{
    return await firestore
        .collection("user")
        .doc(id).update(model.toMap());
  }

  @override
  Future<void> forgetPassword(String email) async{
    return await auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<List<UserModel>> getAllUser() async{
    final data=await firestore.collection("user").get();
    List<UserModel> allUsers =[];
    for(int i=0;i<data.docs.length;i++){
      allUsers.add(UserModel.fromMap(data.docs[i].data()));
    }
    return allUsers;
  }

  @override
  Future<UserModel> getUserById(String id) async{
    final response=await firestore.collection("user").doc(id).get();
    final user = response.data();
    if (user==null){
      throw Exception("Unable to fetch user");
    }
    return UserModel.fromMap(user);

  }

  @override
  Future<String> logIn(String email, String password) async{
    final user = await auth.signInWithEmailAndPassword(
        email: email,
        password: password
    );
    final userId = user.user?.uid;
    if (userId == null){
      throw Exception("Invalid Login");
    }
    return userId;
  }

  @override
  Future<void> logOut() async{
    return await auth.signOut();
  }

  @override
  Future<String> register(String email, String password) async{
    final user = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password
    );
    final userId = user.user?.uid;
    if (userId == null){
      throw Exception("Unable to register.");
    }
    return userId;
  }
}
