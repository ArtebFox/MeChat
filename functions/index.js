const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

// 🚀 Quand un like est ajouté
exports.sendLikeNotification = functions.firestore
    .document("posts/{postId}")
    .onUpdate(async (change, context) => {
      const before = change.before.data();
      const after = change.after.data();

      // Vérifier si un like a été ajouté
      if (after.likes <= before.likes) return null;

      const postOwnerId = after.uid;
      const likerArray = after.likedBy || [];
      const lastLiker = likerArray[likerArray.length - 1];

      if (!lastLiker || !postOwnerId) return null;
      if (lastLiker === postOwnerId) return null; // auteur like son propre post

      // 🔎 Récupérer le token
      const userDoc = await admin.firestore().collection("users").doc(postOwnerId).get();
      if (!userDoc.exists) return null;

      const fcmTokens = userDoc.data()?.fcmTokens || [];
      if (fcmTokens.length === 0) return null;

      // 📲 Envoyer la notif
      const payload = {
        notification: {
          title: "Nouveau Like ❤️",
          body: "Quelqu’un a aimé ton post !",
        },
        data: {
          type: "like",
          postId: context.params.postId,
        }
      };

      return admin.messaging().sendToDevice(fcmTokens, payload);
    });


// 🚀 Quand un commentaire est ajouté
exports.sendCommentNotification = functions.firestore
    .document("posts/{postId}/comments/{commentId}")
    .onCreate(async (snap, context) => {
      const comment = snap.data();
      const postId = context.params.postId;

      const postDoc = await admin.firestore().collection("posts").doc(postId).get();
      if (!postDoc.exists) return null;

      const postOwnerId = postDoc.data()?.uid;
      if (!postOwnerId) return null;
      if (comment.uid === postOwnerId) return null; // auteur commente son propre post

      const userDoc = await admin.firestore().collection("users").doc(postOwnerId).get();
      if (!userDoc.exists) return null;

      const fcmTokens = userDoc.data()?.fcmTokens || [];
      if (fcmTokens.length === 0) return null;

      const payload = {
        notification: {
          title: "Nouveau Commentaire 💬",
          body: `${comment.username || "Quelqu’un"} a commenté ton post`,
        },
        data: {
          type: "comment",
          postId: postId,
        }
      };

      return admin.messaging().sendToDevice(fcmTokens, payload);
    });
