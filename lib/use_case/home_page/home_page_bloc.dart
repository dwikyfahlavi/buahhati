import 'package:buah_hati/data/models/content_list_model.dart';
import 'package:buah_hati/data/models/drug_list_model.dart';
import 'package:buah_hati/data/models/myth_fact_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';

class HomePageBloc {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<ContentItem> contentList = [];
  List<MythFact> mythsFactsList = [];
  List<Drug> drugList = [];
  String? indexPage;

  final BehaviorSubject<int> _behaviorSubjectIndexPage =
      BehaviorSubject<int>.seeded(0);

  final BehaviorSubject<List<ContentItem>> _behaviorSubjectListContent =
      BehaviorSubject<List<ContentItem>>.seeded([]);

  final BehaviorSubject<List<MythFact>> _behaviorSubjectListMythsFacts =
      BehaviorSubject<List<MythFact>>.seeded([]);

  ValueStream<int> get indexPageStream => _behaviorSubjectIndexPage.stream;
  ValueStream<List<ContentItem>> get contentListStream =>
      _behaviorSubjectListContent.stream;
  ValueStream<List<MythFact>> get mythsFactsListStream =>
      _behaviorSubjectListMythsFacts.stream;

  initData() async {
    await fetchContent();
    await fetchMythsAndFacts();
  }

  Future<void> fetchMythsAndFacts() async {
    try {
      final querySnapshot = await _firestore.collection('myth_fact').get();
      final List<MythFact> fetchedData = querySnapshot.docs.map((doc) {
        return MythFact.fromFirestore(doc.data(), doc.id);
      }).toList();

      mythsFactsList = fetchedData;
      _behaviorSubjectListMythsFacts.sink.add(mythsFactsList);
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching myths and facts: $e');
      }
    }
  }

  Future<void> fetchContent() async {
    try {
      final querySnapshot = await _firestore.collection('content_items').get();
      contentList = querySnapshot.docs
          .map((doc) => ContentItem.fromFirestore(doc.data(), doc.id))
          .toList();
      _behaviorSubjectListContent.sink.add(contentList);
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching content: $e');
      }
    }
  }

  // Add a new content item to Firestore
  Future<void> addContentItem(ContentItem item) async {
    try {
      await _firestore.collection('content_items').add(item.toFirestore());
      fetchContent(); // Refresh content list
    } catch (e) {
      if (kDebugMode) {
        print('Error adding content: $e');
      }
    }
  }

  // Add a new content item to Firestore
  Future<void> addMythFactItem(MythFact item) async {
    try {
      await _firestore.collection('myth_fact').add(item.toFirestore());
      fetchMythsAndFacts(); // Refresh content list
    } catch (e) {
      if (kDebugMode) {
        print('Error adding content: $e');
      }
    }
  }

  changeIndexPage(int page) {
    initData();
    _behaviorSubjectIndexPage.sink.add(page);
  }

  changeExpandedState(bool isExpanded, int index) {
    mythsFactsList[index].isExpanded = isExpanded;
    _behaviorSubjectListMythsFacts.sink.add(mythsFactsList);
  }

  dispose() {
    _behaviorSubjectIndexPage.close();
    _behaviorSubjectListContent.close();
    _behaviorSubjectListMythsFacts.close();
  }
}
