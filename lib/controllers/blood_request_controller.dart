import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:healio/models/blood_request_model.dart';

class BloodRequestController extends GetxController{
  var bloodRequest = <BloodRequest>[].obs;

  @override
  void onInit() {
    super.onInit();
    _listenToRequests();
  }

  void _listenToRequests() {
    FirebaseFirestore.instance
        .collection('bloodRequests')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      final List<BloodRequest> requests = snapshot.docs.map((doc) {
        final data = doc.data();
        final timestamp = (data['timestamp'] as Timestamp?)?.toDate();
        if (timestamp == null) return null;

        // Filter out entries older than 36 hours
        if (DateTime.now().difference(timestamp).inHours > 36) return null;

        return BloodRequest.fromMap(doc.id, data);
      }).whereType<BloodRequest>().toList();

      bloodRequest.value = requests;
    });
  }
}

