import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("loan_clean.csv")

print(df.columns.tolist())



df["high_risk"] = (
    df["loan_status"].astype(str).str.strip().isin(
        ["Charged Off", "Late (31-120 days)"]
    )
    |
    df["grade"].astype(str).str.strip().isin(["E", "F", "G"])
)

print("Total High Risk Loans:", df["high_risk"].sum())

print(df[df["high_risk"] == True][
    ["loan_id", "loan_status", "grade", "funded_amount", "state"]
].head(10))

print("Loan Status:")
print(df["loan_status"].value_counts())

print("\nLoan Grade:")
print(df["grade"].value_counts())

def classify_risk(row):
    if row["loan_status"] in ["Charged Off", "Default", "Late (31-120 days)"]:
        return "High Risk"
    elif row["loan_status"] in ["Late (16-30 days)", "In Grace Period"]:
        return "Medium Risk"
    elif row["grade"] in ["E", "F", "G"]:
        return "Medium Risk"
    else:
        return "Low Risk"

df["risk_category"] = df.apply(classify_risk, axis=1)

print(df["risk_category"].value_counts())

risk_summary = df.groupby("risk_category").agg(
    Total_Loans=("loan_id", "count"),
    Total_Funded_Amount=("funded_amount", "sum"),
    Average_Interest_Rate=("int_rate", "mean")
).reset_index()

print(risk_summary)

risk_counts = df["risk_category"].value_counts()

plt.figure(figsize=(8, 5))
risk_counts.plot(kind="bar")

plt.title("Loan Risk Category Distribution")
plt.xlabel("Risk Category")
plt.ylabel("Number of Loans")
plt.xticks(rotation=0)
plt.tight_layout()
plt.show()

high_risk_watchlist = df[
    df["risk_category"] == "High Risk"
].copy()


high_risk_watchlist = high_risk_watchlist[
    ["loan_id", "loan_status", "grade",
     "funded_amount", "int_rate", "state"]
]


high_risk_watchlist.to_csv(
    "high_risk_watchlist.csv",
    index=False
)

print("High-Risk Watchlist Created Successfully!")
print("Total High-Risk Loans:", len(high_risk_watchlist))

high_risk_watchlist.head()

print("AI-Based Loan Risk Insights")

total_loans = len(df)
high_risk = (df["risk_category"] == "High Risk").sum()
high_risk_percentage = (high_risk / total_loans) * 100

print("Total Loans:", total_loans)
print("High Risk Loans:", high_risk)
print("High Risk Percentage:", round(high_risk_percentage, 2), "%")

print("\nTop 5 States with High-Risk Loans:")

print(
    high_risk_watchlist["state"]
    .value_counts()
    .head(5)
)

print(df["loan_status"].value_counts())

%pip install scikit-learn

import sklearn
print("Scikit-learn installed successfully!")
print(sklearn.__version__)

ml_df = df[
    df["loan_status"].isin(["Fully Paid", "Charged Off"])
].copy()

ml_df["default"] = (
    ml_df["loan_status"] == "Charged Off"
).astype(int)

print("ML Dataset Shape:", ml_df.shape)

print("\nTarget Distribution:")
print(ml_df["loan_status"].value_counts())

print("\nTarget Labels:")
print(ml_df["default"].value_counts())

print(ml_df.columns.tolist())

y = ml_df["default"]

X = ml_df.drop(
    columns=["loan_status", "default"],
    errors="ignore"
)

print("X Shape:", X.shape)
print("y Shape:", y.shape)

X = X.drop(columns=["loan_id"], errors="ignore")

print("Updated X Shape:", X.shape)
print("Columns:", X.columns.tolist())

drop_cols = [
    "loan_status",
    "default",
    "loan_id",
    "customer_id",
    "description",
    "high_risk",
    "risk_category",
    "issue_d",
    "issue_date"
]

X = ml_df.drop(columns=drop_cols, errors="ignore")


cat_cols = X.select_dtypes(
    include=["object", "category"]
).columns.tolist()


X = pd.get_dummies(
    X,
    columns=cat_cols,
    drop_first=True,
    dtype="uint8",
    sparse=True
)

print("Encoded X Shape:", X.shape)
print("Encoding Completed Successfully!")

print("Total Missing Values:", X.isna().sum().sum())

print("\nMissing Values by Column:")
print(X.isna().sum()[X.isna().sum() > 0])

from sklearn.model_selection import train_test_split

X_train, X_test, y_train, y_test = train_test_split(
    X,
    y,
    test_size=0.20,
    random_state=42,
    stratify=y
)

print("Training Data:", X_train.shape)
print("Testing Data:", X_test.shape)
print("Training Target:", y_train.shape)
print("Testing Target:", y_test.shape)

from sklearn.ensemble import RandomForestClassifier

rf_model = RandomForestClassifier(
    n_estimators=100,
    random_state=42,
    class_weight="balanced",
    n_jobs=-1
)


rf_model.fit(X_train, y_train)

print("Random Forest Model Trained Successfully")

from sklearn.metrics import (
    accuracy_score,
    classification_report,
    confusion_matrix
)


y_pred = rf_model.predict(X_test)

accuracy = accuracy_score(y_test, y_pred)

print("Model Accuracy:", round(accuracy * 100, 2), "%")

print("\nClassification Report:")
print(classification_report(
    y_test,
    y_pred,
    target_names=["Fully Paid", "Charged Off"]
))

print("\nConfusion Matrix:")
print(confusion_matrix(y_test, y_pred))

y_probability = rf_model.predict_proba(X_test)[:, 1]

y_pred_new = (y_probability >= 0.30).astype(int)

print("Classification Report with 0.30 Threshold:")

print(classification_report(
    y_test,
    y_pred_new,
    target_names=["Fully Paid", "Charged Off"]
))

print("Confusion Matrix:")
print(confusion_matrix(y_test, y_pred_new))


predictions = pd.DataFrame({
    "loan_id": ml_df.loc[X_test.index, "loan_id"],
    "Actual_Status": y_test.map({
        0: "Fully Paid",
        1: "Charged Off"
    }),
    "Predicted_Status": pd.Series(
        y_pred_new, index=X_test.index
    ).map({
        0: "Fully Paid",
        1: "Charged Off"
    }),
    "Default_Probability": y_probability
})

predictions.to_csv(
    "loan_risk_predictions.csv",
    index=False
)

print("Risk Predictions CSV Created Successfully!")
print(predictions.head())

from sklearn.metrics import classification_report

report = classification_report(
    y_test,
    y_pred_new,
    target_names=["Fully Paid", "Charged Off"]
)

with open("risk_summary.txt", "w") as file:
    file.write("GOLDMAN SACHS LOAN RISK ANALYSIS\n")
    file.write("================================\n\n")
    file.write(f"Model Accuracy: {accuracy * 100:.2f}%\n\n")
    file.write("Classification Report:\n")
    file.write(report)

print("Risk Summary Report Created Successfully!")

state_risk = high_risk_watchlist["state"].value_counts().head(10)

plt.figure(figsize=(10, 6))

state_risk.plot(kind="bar")

plt.title("Top 10 States with High-Risk Loans")
plt.xlabel("State")
plt.ylabel("Number of High-Risk Loans")
plt.xticks(rotation=45)
plt.tight_layout()

plt.savefig("risk_by_state.png", dpi=300, bbox_inches="tight")
plt.show()
print("Risk by State Chart Saved Successfully!")

