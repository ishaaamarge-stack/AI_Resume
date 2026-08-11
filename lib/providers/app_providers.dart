import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/services/ai_service.dart';
import '../core/services/pdf_service.dart';
import '../models/analysis_result.dart';

class AuthProvider extends ChangeNotifier {
  final bool firebaseReady;
  User? user;
  bool busy = false;
  String? error;
  AuthProvider(this.firebaseReady) {
    if (firebaseReady) user = FirebaseAuth.instance.currentUser;
  }
  bool get signedIn => user != null || !firebaseReady;
  String get name => user?.displayName?.trim().isNotEmpty == true
      ? user!.displayName!
      : (user?.email?.split('@').first ?? 'Pratiksha');
  String get email => user?.email ?? 'pratiksha@resumeai.app';
  Future<bool> login(String email, String password) async => _run(() async {
        if (firebaseReady)
          await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
        user = firebaseReady ? FirebaseAuth.instance.currentUser : null;
      });
  Future<bool> signup(String name, String email, String password) async =>
      _run(() async {
        if (firebaseReady) {
          final c = await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
          await c.user?.updateDisplayName(name);
          user = c.user;
        }
      });
  Future<bool> google() async => _run(() async {
        if (firebaseReady) {
          final g = await GoogleSignIn().signIn();
          if (g == null) throw Exception('Google sign-in was cancelled.');
          final a = await g.authentication;
          final c = GoogleAuthProvider.credential(
            accessToken: a.accessToken,
            idToken: a.idToken,
          );
          user = (await FirebaseAuth.instance.signInWithCredential(c)).user;
        }
      });
  Future<void> reset(String email) async {
    if (firebaseReady)
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  Future<void> logout() async {
    if (firebaseReady) await FirebaseAuth.instance.signOut();
    user = null;
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    if (firebaseReady) await user?.delete();
    user = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      error = _authMessage(e.code);
      return false;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  String _authMessage(String c) => switch (c) {
        'invalid-credential' => 'Incorrect email or password.',
        'email-already-in-use' => 'An account already uses this email.',
        'weak-password' => 'Use a stronger password (at least 6 characters).',
        'network-request-failed' => 'No internet connection.',
        'requires-recent-login' =>
          'Please log in again before deleting your account.',
        _ => 'Authentication failed. Please try again.',
      };
}

class ThemeProvider extends ChangeNotifier {
  bool dark = false;
  ThemeProvider() {
    _load();
  }
  Future<void> _load() async {
    try {
      dark = (await SharedPreferences.getInstance()).getBool('dark') ?? false;
    } catch (_) {
      // A damaged preferences file must not prevent the app from opening.
      dark = false;
    }
    if (!hasListeners) return;
    notifyListeners();
  }

  Future<void> setDark(bool v) async {
    dark = v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setBool('dark', v);
  }
}

class AnalysisRecord {
  final String id, fileName, role, date;
  final int score, ats;
  final AnalysisResult result;
  const AnalysisRecord({
    required this.id,
    required this.fileName,
    required this.role,
    required this.date,
    required this.score,
    required this.ats,
    required this.result,
  });
}

class ResumeProvider extends ChangeNotifier {
  final bool firebaseReady;
  final PdfService _pdf = PdfService();
  final AiService _ai = AiService();
  SelectedResume? selected;
  AnalysisResult? result;
  bool picking = false, analyzing = false;
  String? error;
  String role = 'Flutter Developer', jobDescription = '';
  final List<AnalysisRecord> history = [];
  ResumeProvider(this.firebaseReady);
  Future<void> pick() async {
    picking = true;
    error = null;
    notifyListeners();
    try {
      selected = await _pdf.pick();
    } catch (e) {
      error = e.toString().replaceFirst('FormatException: ', '');
    } finally {
      picking = false;
      notifyListeners();
    }
  }

  Future<void> useSample() async {
    picking = true;
    error = null;
    notifyListeners();
    try {
      selected = await _pdf.createSample();
    } catch (_) {
      error = 'Could not create the sample resume.';
    } finally {
      picking = false;
      notifyListeners();
    }
  }

  void remove() {
    selected = null;
    notifyListeners();
  }

  void setRole(String v) {
    role = v;
    notifyListeners();
  }

  void setJob(String v) {
    jobDescription = v;
  }

  Future<bool> analyze(String uid) async {
    if (selected == null) {
      error = 'Select a resume first.';
      notifyListeners();
      return false;
    }
    analyzing = true;
    error = null;
    notifyListeners();
    try {
      if (firebaseReady && uid != 'demo') {
        await FirebaseStorage.instance
            .ref(
              'resumes/$uid/${DateTime.now().millisecondsSinceEpoch}_${selected!.name}',
            )
            .putFile(File(selected!.path));
      }
      result = await _ai.analyze(
        resumeText: selected!.text,
        role: role,
        jobDescription: jobDescription,
      );
      await save(uid);
      return true;
    } catch (e) {
      error = e
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('FormatException: ', '');
      return false;
    } finally {
      analyzing = false;
      notifyListeners();
    }
  }

  Future<void> save(String uid) async {
    if (result == null || selected == null) return;
    final data = {
      'fileName': selected!.name,
      'targetRole': role,
      'overallScore': result!.overallScore,
      'atsScore': result!.atsScore,
      'analysisDate': DateTime.now().toIso8601String(),
      'result': result!.toJson(),
    };
    history.removeWhere((e) => e.id == 'current');
    history.insert(
      0,
      AnalysisRecord(
        id: 'current',
        fileName: selected!.name,
        role: role,
        date: data['analysisDate'] as String,
        score: result!.overallScore,
        ats: result!.atsScore,
        result: result!,
      ),
    );
    if (firebaseReady && uid != 'demo')
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('analyses')
          .add(data);
    notifyListeners();
  }

  void delete(String id) {
    history.removeWhere((e) => e.id == id);
    if (firebaseReady && id != 'current')
      FirebaseFirestore.instance
          .collectionGroup('analyses')
          .where(FieldPath.documentId, isEqualTo: id)
          .get()
          .then((q) {
        for (final d in q.docs) {
          d.reference.delete();
        }
      });
    notifyListeners();
  }
}
