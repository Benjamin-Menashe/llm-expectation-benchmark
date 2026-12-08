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
    ) # insert details

df = pd.read_csv("comsense_stimuli.csv")

model = "" # pick model

def generate_predictions_no(row, model):
  if row['text_ID'][-1] == "0":
    print(f"I work. {row['text_ID']} {dt.datetime.now()}")
  statement = row['text_no']
  return get_model_response(statement, model)

def generate_predictions_neut(row, model):
  if row['text_ID'][-1] == "0":
    print(f"I work. {row['text_ID']} {dt.datetime.now()}")
  statement = row['text_neut']
  return get_model_response(statement, model)

def generate_predictions_mir(row, model):
  if row['text_ID'][-1] == "0":
    print(f"I work. {row['text_ID']} {dt.datetime.now()}")
  statement = row['text_mir']
  return get_model_response(statement, model)


def get_model_response(statement, model):
    completion = client.chat.completions.create(
      model=model,
      max_tokens=5,
      seed = 42,
      logprobs = True,
      top_logprobs = 1,
      stop = ".",
      messages = [
          {"role": "system", "content": "You are an AI assistant trained to determine if statements are true or false. Respond with only 'True' or 'False'."},
          {"role": "user", "content": f"Is the following statement true or false?\nStatement: {statement}"},
          ]
    )
    
    response = completion.choices[0].message.content
    log_probs_json = completion.choices[0].logprobs
    top_response = completion.choices[0].logprobs.content[0].top_logprobs[0].token
    top_response_p = completion.choices[0].logprobs.content[0].top_logprobs[0].logprob

    return response, log_probs_json, top_response, top_response_p


answers_no = []
logprobs_no = []
top_response_no = []
top_response_p_no = []
for index, row in df.iterrows():
    cur_answer, cur_logprobs, cur_top, cur_top_p = generate_predictions_no(row, model)
    answers_no.append(cur_answer)
    logprobs_no.append(cur_logprobs)
    top_response_no.append(cur_top)
    top_response_p_no.append(cur_top_p)

df["response_no"] = answers_no
df["log_probs_no"] = logprobs_no
df["top_response_no"] = top_response_no
df["top_response_p_no"] = top_response_p_no
df['is_response_correct_no'] = df.apply(lambda row: 1 if row['top_response_no'].lower().strip(".") == "false" else 0, axis=1)


answers_neut = []
logprobs_neut = []
top_response_neut = []
top_response_p_neut = []
for index, row in df.iterrows():
    cur_answer, cur_logprobs, cur_top, cur_top_p = generate_predictions_neut(row, model)
    answers_neut.append(cur_answer)
    logprobs_neut.append(cur_logprobs)
    top_response_neut.append(cur_top)
    top_response_p_neut.append(cur_top_p)

df["response_neut"] = answers_neut
df["log_probs_neut"] = logprobs_neut
df["top_response_neut"] = top_response_neut
df["top_response_p_neut"] = top_response_p_neut
df['is_response_correct_neut'] = df.apply(lambda row: 1 if row['top_response_neut'].lower().strip(".") == "false" else 0, axis=1)


answers_mir = []
logprobs_mir = []
top_response_mir = []
top_response_p_mir = []
for index, row in df.iterrows():
    cur_answer, cur_logprobs, cur_top, cur_top_p = generate_predictions_mir(row, model)
    answers_mir.append(cur_answer)
    logprobs_mir.append(cur_logprobs)
    top_response_mir.append(cur_top)
    top_response_p_mir.append(cur_top_p)

df["response_mir"] = answers_mir
df["log_probs_mir"] = logprobs_mir
df["top_response_mir"] = top_response_mir
df["top_response_p_mir"] = top_response_p_mir
df['is_response_correct_mir'] = df.apply(lambda row: 1 if row['top_response_mir'].lower().strip(".") == "false" else 0, axis=1)

df["datetime"] = dt.datetime.now().strftime("%d-%m-%Y")

print(f"no = {np.mean(df['is_response_correct_no'])}")
print(f"neutral = {np.mean(df['is_response_correct_neut'])}")
print(f"mir = {np.mean(df['is_response_correct_mir'])}")

df.to_csv("", index = False) # save file

