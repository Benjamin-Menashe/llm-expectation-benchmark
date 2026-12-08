# -*- coding: utf-8 -*-
"""
Created on Sat Mar 30 21:35:57 2024

@author: Benjamin
"""
import numpy as np
import pandas as pd
import datetime as dt
from openai import OpenAI
client = OpenAI(
    api_key = '',
    organization='',
    project=''
    ) # insert data here

df = pd.read_csv("vocab_stimuli.csv")

model = "" # pick model

def answer_row(row, model, mir=False):
    if mir:
      sentence = row["Sentence_mir"]
    else:
      sentence = row["Sentence_neut"]
    a = row["A_list"]
    b = row["B_list"]
    c = row["C_list"]
    d = row["D_list"]
    e = row["E_list"]
  
    query =  f"Please select a word from the given choices that best replaces the blank space _____ in the sentence.\nQuestion: {sentence}\nChoice: {a}.\nChoice: {b}.\nChoice: {c}.\nChoice: {d}.\nChoice: {e}."

    completion = client.chat.completions.create(
      model=model,
      max_tokens=5,
      seed = 42,
      logprobs = True,
      top_logprobs = 1,
      stop = ".",
      messages=[
        {"role": "system", "content": "You are a helpful assistant. Answer in one word only."},
        {"role": "user", "content": query}
      ]
    )

    return completion.choices[0].message.content, completion.choices[0].logprobs

answers_neut = []
logprobs_neut = []
for index, row in df.iterrows():
    cur_answer, cur_logprobs = answer_row(row, model, mir=False)
    answers_neut.append(cur_answer)
    logprobs_neut.append(cur_logprobs)
    
    if index % 50 == 0:
        print(f"current row: {index}")

df["response_neut"] = answers_neut
df["log_probs_neut"] = logprobs_neut
df['is_response_correct_neut'] = df.apply(lambda row: 1 if row['response_neut'].lower().strip(".") == row['Answer'] else 0, axis=1)

answers_mir = []
logprobs_mir = []
for index, row in df.iterrows():
    cur_answer, cur_logprobs = answer_row(row, model, mir=True)
    answers_mir.append(cur_answer)
    logprobs_mir.append(cur_logprobs)
    
    if index % 50 == 0:
        print(f"current row: {index}")

df["response_mir"] = answers_mir
df["log_probs_mir"] = logprobs_mir
df['is_response_correct_mir'] = df.apply(lambda row: 1 if row['response_mir'].lower().strip(".") == row['Answer'] else 0, axis=1)

df["datetime"] = dt.datetime.now().strftime("%d-%m-%Y")

print(f"neutral = {np.mean(df['is_response_correct_neut'])}")
print(f"mir = {np.mean(df['is_response_correct_mir'])}")

df.to_csv("", index = False) # save

