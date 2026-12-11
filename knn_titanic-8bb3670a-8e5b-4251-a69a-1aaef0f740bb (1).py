"""
KNN classifier on the Titanic dataset
Features : Sex, Pclass, Age, Fare
Label    : Survived (0 = died, 1 = survived)
"""

# ============================================================
# 1. Import the required libraries
# ============================================================
import pandas as pd
import matplotlib.pyplot as plt

from sklearn.model_selection import train_test_split
from sklearn.impute import SimpleImputer
from sklearn.preprocessing import StandardScaler
from sklearn.neighbors import KNeighborsClassifier
from sklearn.metrics import (accuracy_score, precision_score, recall_score,
                             f1_score, confusion_matrix, ConfusionMatrixDisplay)


# ============================================================
# 2. Load the dataset
# ============================================================
DATA_PATH = r"C:\Users\beraz\OneDrive\Desktop\titanic-137d490e-8b5b-4c03-a6cb-5792e80f2dc0.csv"
df = pd.read_csv(DATA_PATH)

print("Dataset shape:", df.shape)
print(df.head())


# ============================================================
# 3. Select features (X) and label (y)
# ============================================================
features = ["Sex", "Pclass", "Age", "Fare"]
X = df[features].copy()
y = df["Survived"]

print("\nMissing values in the selected features:")
print(X.isnull().sum())

print("\nClass balance (0 = died, 1 = survived):")
print(y.value_counts())


# ============================================================
# 4. Encode the text feature: Sex -> number
# ============================================================
# This is a fixed rule (nothing is learned from the data),
# so it is safe to do before splitting.
X["Sex"] = X["Sex"].map({"male": 0, "female": 1})


# ============================================================
# 5. Split the dataset: 60% train, 20% validation, 20% test
# ============================================================
# First split off the test set (20% of all rows) ...
X_trainval, X_test, y_trainval, y_test = train_test_split(
    X, y, test_size=0.20, stratify=y, random_state=42)

# ... then split the remaining 80% into train (60%) and validation (20%)
X_train, X_val, y_train, y_val = train_test_split(
    X_trainval, y_trainval, test_size=0.25, stratify=y_trainval, random_state=42)

print(f"\nTrain: {len(X_train)} rows | Validation: {len(X_val)} rows | Test: {len(X_test)} rows")


# ============================================================
# 6. Fill missing values and standardise
# ============================================================
# Both steps LEARN numbers from the data (median, mean, std).
# Rule: fit() on the TRAINING set only, then transform() every set.
# Learning from all rows would leak validation/test information into training.

# 6a. Fill missing values with the median
imputer = SimpleImputer(strategy="median")
imputer.fit(X_train)                        # learn the median from TRAIN only
X_train_filled = imputer.transform(X_train) # fill train with that median
X_val_filled = imputer.transform(X_val)     # fill validation with the SAME median

print("Median age (from training set) used for missing ages:",
      imputer.statistics_[2])               # Age is the 3rd feature (index 2)

# 6b. Standardise every feature (mean = 0, std = 1)
scaler = StandardScaler()
scaler.fit(X_train_filled)                          # learn mean and std from TRAIN only
X_train_scaled = scaler.transform(X_train_filled)   # scale train
X_val_scaled = scaler.transform(X_val_filled)       # scale validation with the SAME mean/std


# ============================================================
# 7. Train KNN with K = 3, 5, 7, 9 and validate
# ============================================================
k_values = [3, 5, 7, 9]
results = []

for k in k_values:
    knn = KNeighborsClassifier(n_neighbors=k)
    knn.fit(X_train_scaled, y_train)                           # learn from train

    val_acc = accuracy_score(y_val, knn.predict(X_val_scaled))  # check on validation

    results.append({"K": k, "Validation accuracy": val_acc})

results_df = pd.DataFrame(results)
print("\nAccuracy for different K values:")
print(results_df.to_string(index=False, float_format="%.4f"))


# ============================================================
# 8. Choose the best K (highest validation accuracy)
#    If two K values tie, idxmax() picks the first one (the smaller K).
# ============================================================
best_k = int(results_df.loc[results_df["Validation accuracy"].idxmax(), "K"])
print(f"\nBest K (highest validation accuracy) = {best_k}")


# ============================================================
# 9. Final model: train on train + validation, test on the test set
# ============================================================
# The final model trains on train + validation, so we repeat step 6:
# learn the median, mean and std again, this time from train + validation
# (more rows = better estimates). The test set is still never used for learning.

# 9a. Fill missing values
imputer_final = SimpleImputer(strategy="median")
imputer_final.fit(X_trainval)                           # learn median from train + validation
X_trainval_filled = imputer_final.transform(X_trainval)
X_test_filled = imputer_final.transform(X_test)         # fill test with the SAME median

# 9b. Standardise
scaler_final = StandardScaler()
scaler_final.fit(X_trainval_filled)                     # learn mean/std from train + validation
X_trainval_scaled = scaler_final.transform(X_trainval_filled)
X_test_scaled = scaler_final.transform(X_test_filled)   # scale test with the SAME mean/std

# 9c. Train the final model and predict on the test set
final_knn = KNeighborsClassifier(n_neighbors=best_k)
final_knn.fit(X_trainval_scaled, y_trainval)

y_pred = final_knn.predict(X_test_scaled)


# ============================================================
# 10. Confusion matrix and evaluation metrics (positive class = Survived)
# ============================================================
cm = confusion_matrix(y_test, y_pred)
tn, fp, fn, tp = cm.ravel()

accuracy = accuracy_score(y_test, y_pred)
precision = precision_score(y_test, y_pred)
recall = recall_score(y_test, y_pred)
f1 = f1_score(y_test, y_pred)

print("\n========== Final test results ==========")
print(f"K = {best_k}, trained on {len(X_trainval)} rows, tested on {len(X_test)} rows\n")
print("Confusion matrix:")
print(f"  TN (died, predicted died)          = {tn}")
print(f"  FP (died, predicted survived)      = {fp}")
print(f"  FN (survived, predicted died)      = {fn}")
print(f"  TP (survived, predicted survived)  = {tp}\n")

print(f"Accuracy  = (TP + TN) / total       = ({tp} + {tn}) / {len(y_test)} = {accuracy:.4f}")
print(f"Precision = TP / (TP + FP)          = {tp} / ({tp} + {fp}) = {precision:.4f}")
print(f"Recall    = TP / (TP + FN)          = {tp} / ({tp} + {fn}) = {recall:.4f}")
print(f"F1-score  = 2 x P x R / (P + R)     = {f1:.4f}")

disp = ConfusionMatrixDisplay(confusion_matrix=cm,
                              display_labels=["Died (0)", "Survived (1)"])
disp.plot(cmap="Blues", values_format="d")
plt.title(f"KNN (K = {best_k}) - confusion matrix on test set")
plt.tight_layout()
plt.show()
